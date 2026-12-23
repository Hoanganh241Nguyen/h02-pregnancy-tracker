package com.mitora.mama_journey

import java.io.DataInputStream
import java.io.File
import java.io.InputStream
import java.io.OutputStream
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.security.MessageDigest
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.CipherInputStream
import javax.crypto.Mac
import javax.crypto.spec.IvParameterSpec
import javax.crypto.spec.SecretKeySpec

/**
 * Password envelope for backup files. Streamed so large photo backups never
 * need to fit in memory.
 *
 *   "MAMAENC1" | iterations:int32 | salt[16] | iv[16] | AES-256-CBC data | HMAC-SHA256[32]
 *
 * Keys come from PBKDF2-HMAC-SHA256 (implemented here because the JCA name is
 * only available from API 26). The MAC covers everything before it
 * (encrypt-then-MAC) and is checked before any byte is decrypted.
 */
object BackupCrypto {
    private val MAGIC = "MAMAENC1".toByteArray(Charsets.US_ASCII)
    private const val ITERATIONS = 120_000
    private const val HEADER = 8 + 4 + 16 + 16
    private const val MAC_LEN = 32

    class WrongPassword : Exception()
    class Corrupt : Exception()

    fun isEncrypted(file: File): Boolean {
        if (file.length() < MAGIC.size) return false
        val head = ByteArray(MAGIC.size)
        file.inputStream().use { DataInputStream(it).readFully(head) }
        return head.contentEquals(MAGIC)
    }

    private fun pbkdf2(password: CharArray, salt: ByteArray, iterations: Int, length: Int): ByteArray {
        val mac = Mac.getInstance("HmacSHA256")
        mac.init(SecretKeySpec(String(password).toByteArray(Charsets.UTF_8), "HmacSHA256"))
        val out = ByteArray(length)
        var block = 1
        var offset = 0
        while (offset < length) {
            mac.update(salt)
            mac.update(ByteBuffer.allocate(4).putInt(block).array())
            var u = mac.doFinal()
            val t = u.copyOf()
            for (i in 1 until iterations) {
                u = mac.doFinal(u)
                for (j in t.indices) t[j] = (t[j].toInt() xor u[j].toInt()).toByte()
            }
            val n = minOf(t.size, length - offset)
            System.arraycopy(t, 0, out, offset, n)
            offset += n
            block++
        }
        return out
    }

    private fun keys(password: String, salt: ByteArray, iterations: Int): Pair<SecretKeySpec, SecretKeySpec> {
        val material = pbkdf2(password.toCharArray(), salt, iterations, 64)
        return SecretKeySpec(material.copyOfRange(0, 32), "AES") to
            SecretKeySpec(material.copyOfRange(32, 64), "HmacSHA256")
    }

    fun encrypt(input: InputStream, output: OutputStream, password: String) {
        val random = SecureRandom()
        val salt = ByteArray(16).also(random::nextBytes)
        val iv = ByteArray(16).also(random::nextBytes)
        val (aes, macKey) = keys(password, salt, ITERATIONS)
        val cipher = Cipher.getInstance("AES/CBC/PKCS5Padding")
        cipher.init(Cipher.ENCRYPT_MODE, aes, IvParameterSpec(iv))
        val mac = Mac.getInstance("HmacSHA256").apply { init(macKey) }
        fun emit(bytes: ByteArray?) {
            if (bytes == null || bytes.isEmpty()) return
            mac.update(bytes)
            output.write(bytes)
        }
        emit(MAGIC)
        emit(ByteBuffer.allocate(4).putInt(ITERATIONS).array())
        emit(salt)
        emit(iv)
        val buf = ByteArray(64 * 1024)
        while (true) {
            val n = input.read(buf)
            if (n < 0) break
            emit(cipher.update(buf, 0, n))
        }
        emit(cipher.doFinal())
        output.write(mac.doFinal())
        output.flush()
    }

    fun decrypt(source: File, target: File, password: String) {
        val total = source.length()
        if (total < HEADER + 16 + MAC_LEN) throw Corrupt()
        val header = ByteArray(HEADER)
        source.inputStream().use { DataInputStream(it).readFully(header) }
        if (!header.copyOfRange(0, 8).contentEquals(MAGIC)) throw Corrupt()
        val iterations = ByteBuffer.wrap(header, 8, 4).int
        if (iterations < 10_000 || iterations > 5_000_000) throw Corrupt()
        val salt = header.copyOfRange(12, 28)
        val iv = header.copyOfRange(28, 44)
        val (aes, macKey) = keys(password, salt, iterations)

        // Pass 1: authenticate before decrypting.
        val bodyEnd = total - MAC_LEN
        val mac = Mac.getInstance("HmacSHA256").apply { init(macKey) }
        source.inputStream().use { input ->
            val buf = ByteArray(64 * 1024)
            var left = bodyEnd
            while (left > 0) {
                val n = input.read(buf, 0, minOf(buf.size.toLong(), left).toInt())
                if (n < 0) throw Corrupt()
                mac.update(buf, 0, n)
                left -= n
            }
        }
        val expected = ByteArray(MAC_LEN)
        RandomAccessFile(source, "r").use { it.seek(bodyEnd); it.readFully(expected) }
        if (!MessageDigest.isEqual(mac.doFinal(), expected)) throw WrongPassword()

        // Pass 2: decrypt the authenticated ciphertext.
        val cipher = Cipher.getInstance("AES/CBC/PKCS5Padding")
        cipher.init(Cipher.DECRYPT_MODE, aes, IvParameterSpec(iv))
        source.inputStream().use { raw ->
            var skip = HEADER.toLong()
            while (skip > 0) skip -= raw.skip(skip).also { if (it <= 0) throw Corrupt() }
            val body = object : InputStream() {
                var left = bodyEnd - HEADER
                override fun read(): Int {
                    if (left <= 0) return -1
                    left--
                    return raw.read()
                }
                override fun read(b: ByteArray, off: Int, len: Int): Int {
                    if (left <= 0) return -1
                    val n = raw.read(b, off, minOf(len.toLong(), left).toInt())
                    if (n > 0) left -= n
                    return n
                }
            }
            try {
                CipherInputStream(body, cipher).use { plain ->
                    target.outputStream().use { out -> plain.copyTo(out, 64 * 1024) }
                }
            } catch (e: Exception) {
                target.delete()
                throw Corrupt()
            }
        }
    }
}
