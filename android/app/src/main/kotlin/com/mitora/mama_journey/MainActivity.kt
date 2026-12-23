package com.mitora.mama_journey

import android.Manifest
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.net.Uri
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import java.io.File
import java.util.UUID
import android.os.Build
import android.provider.DocumentsContract
import android.view.ViewTreeObserver
import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var journeyOpenChannel: MethodChannel? = null
    private var pendingPermission: MethodChannel.Result? = null
    private var pendingPhoto: MethodChannel.Result? = null
    private val photoRequest = 2202
    private val backupSaveRequest = 2203
    private val backupOpenRequest = 2204
    private var pendingBackup: MethodChannel.Result? = null
    private var pendingBackupSource: File? = null
    private var pendingBackupPassword: String? = null
    private var pendingAuth: MethodChannel.Result? = null
    private fun backupDirectory(): File = File(cacheDir, "mama_backup").apply { mkdirs() }

    private fun finishBackup(value: Any?) = runOnUiThread {
        val r = pendingBackup
        pendingBackup = null
        pendingBackupSource = null
        pendingBackupPassword = null
        r?.success(value)
    }
    private fun failBackup(code: String) = runOnUiThread {
        val r = pendingBackup
        pendingBackup = null
        pendingBackupSource = null
        pendingBackupPassword = null
        r?.error(code, code, null)
    }

    // Writes the prepared backup (encrypted when a password was given) to the
    // document the user created. The plain temporary file is always deleted.
    private fun writeBackup(uri: Uri) {
        val source = pendingBackupSource ?: return failBackup("BACKUP_SOURCE")
        val password = pendingBackupPassword
        Thread {
            try {
                contentResolver.openOutputStream(uri, "wt")?.use { out ->
                    source.inputStream().use { input ->
                        if (password.isNullOrEmpty()) input.copyTo(out, 64 * 1024)
                        else BackupCrypto.encrypt(input, out, password)
                    }
                } ?: throw IllegalStateException("Cannot open destination")
                source.delete()
                finishBackup(true)
            } catch (e: Throwable) {
                source.delete()
                try { DocumentsContract.deleteDocument(contentResolver, uri) } catch (_: Throwable) {}
                failBackup("BACKUP_WRITE")
            }
        }.start()
    }

    // Copies the chosen document into private cache so Dart can read it.
    private fun readBackup(uri: Uri) {
        Thread {
            val target = File(backupDirectory(), "picked.bin")
            try {
                contentResolver.openInputStream(uri)?.use { input ->
                    target.outputStream().use { out ->
                        val buf = ByteArray(64 * 1024)
                        var total = 0L
                        while (true) {
                            val n = input.read(buf)
                            if (n < 0) break
                            total += n
                            if (total > 2L * 1024 * 1024 * 1024) throw IllegalArgumentException("Too large")
                            out.write(buf, 0, n)
                        }
                    }
                } ?: throw IllegalStateException("Cannot read")
                finishBackup(mapOf("path" to target.absolutePath, "encrypted" to BackupCrypto.isEncrypted(target)))
            } catch (e: Throwable) {
                target.delete()
                failBackup("BACKUP_READ")
            }
        }.start()
    }

    private fun biometricAvailable(): Boolean {
        if (Build.VERSION.SDK_INT >= 30) {
            val m = getSystemService(android.hardware.biometrics.BiometricManager::class.java) ?: return false
            return m.canAuthenticate(android.hardware.biometrics.BiometricManager.Authenticators.BIOMETRIC_WEAK) ==
                android.hardware.biometrics.BiometricManager.BIOMETRIC_SUCCESS
        }
        if (Build.VERSION.SDK_INT == 29) {
            val m = getSystemService(android.hardware.biometrics.BiometricManager::class.java) ?: return false
            @Suppress("DEPRECATION")
            return m.canAuthenticate() == android.hardware.biometrics.BiometricManager.BIOMETRIC_SUCCESS
        }
        return false
    }

    private fun authenticate(title: String, subtitle: String, cancel: String, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 29 || !biometricAvailable()) { result.success(false); return }
        if (pendingAuth != null) { result.success(false); return }
        pendingAuth = result
        fun done(ok: Boolean) {
            val r = pendingAuth ?: return
            pendingAuth = null
            r.success(ok)
        }
        try {
            val prompt = android.hardware.biometrics.BiometricPrompt.Builder(this)
                .setTitle(title)
                .setSubtitle(subtitle)
                .setConfirmationRequired(false)
                .setNegativeButton(cancel, mainExecutor) { _, _ -> done(false) }
                .build()
            prompt.authenticate(android.os.CancellationSignal(), mainExecutor,
                object : android.hardware.biometrics.BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(r: android.hardware.biometrics.BiometricPrompt.AuthenticationResult?) = done(true)
                    override fun onAuthenticationError(code: Int, msg: CharSequence?) = done(false)
                })
        } catch (_: Throwable) { done(false) }
    }
    private fun photoDirectory(): File = File(filesDir, "mama_photos").apply { mkdirs() }

    // Only the system-selected image is readable. Copy a downsampled JPEG
    // into internal app storage; do not retain source URI or location EXIF.
    private fun importPhoto(uri: Uri): String {
        val tmp = File.createTempFile("mama_import_", ".tmp", cacheDir)
        val target = File(photoDirectory(), UUID.randomUUID().toString()+".jpg")
        try {
            contentResolver.openInputStream(uri)?.use { input ->
                tmp.outputStream().use { out ->
                    val buf = ByteArray(64 * 1024)
                    var total = 0L
                    while (true) {
                        val n = input.read(buf)
                        if (n < 0) break
                        total += n
                        if (total > 25L * 1024 * 1024) throw IllegalArgumentException("Image exceeds 25 MB")
                        out.write(buf, 0, n)
                    }
                }
            } ?: throw IllegalArgumentException("Cannot read image")
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(tmp.path, bounds)
            if (bounds.outWidth < 1 || bounds.outHeight < 1 || bounds.outWidth > 30000 || bounds.outHeight > 30000)
                throw IllegalArgumentException("Invalid image dimensions")
            var bitmap: Bitmap
            if (Build.VERSION.SDK_INT >= 28) {
                bitmap = ImageDecoder.decodeBitmap(ImageDecoder.createSource(tmp)) { decoder, info, _ ->
                    val w=info.size.width; val h=info.size.height
                    val scale=minOf(1.0,1800.0/maxOf(w,h))
                    decoder.allocator=ImageDecoder.ALLOCATOR_SOFTWARE
                    decoder.setTargetSize(maxOf(1,(w*scale).toInt()),maxOf(1,(h*scale).toInt()))
                }
            } else {
                val opts=BitmapFactory.Options().apply {
                    inSampleSize=1
                    while (maxOf(bounds.outWidth,bounds.outHeight)/inSampleSize>2400) inSampleSize*=2
                }
                bitmap=BitmapFactory.decodeFile(tmp.path,opts) ?: throw IllegalArgumentException("Invalid image")
                if (Build.VERSION.SDK_INT >= 24) {
                    val orientation=try { ExifInterface(tmp.path).getAttributeInt(
                        ExifInterface.TAG_ORIENTATION,ExifInterface.ORIENTATION_NORMAL) }catch(_:Exception){1}
                    val matrix=Matrix()
                    when(orientation) {
                        2 -> matrix.setScale(-1f,1f)
                        3 -> matrix.setRotate(180f)
                        4 -> matrix.setScale(1f,-1f)
                        5 -> { matrix.setRotate(90f);matrix.postScale(-1f,1f) }
                        6 -> matrix.setRotate(90f)
                        7 -> { matrix.setRotate(-90f);matrix.postScale(-1f,1f) }
                        8 -> matrix.setRotate(-90f)
                    }
                    if (!matrix.isIdentity) {
                        val rotated=Bitmap.createBitmap(bitmap,0,0,bitmap.width,bitmap.height,matrix,true)
                        if(rotated!==bitmap)bitmap.recycle()
                        bitmap=rotated
                    }
                }
                val scale=minOf(1.0,1800.0/maxOf(bitmap.width,bitmap.height))
                if(scale<1.0) {
                    val resized=Bitmap.createScaledBitmap(bitmap,maxOf(1,(bitmap.width*scale).toInt()),maxOf(1,(bitmap.height*scale).toInt()),true)
                    if(resized!==bitmap)bitmap.recycle()
                    bitmap=resized
                }
            }
            try {
                target.outputStream().use { out ->
                    if(!bitmap.compress(Bitmap.CompressFormat.JPEG,88,out)) throw IllegalStateException("Image encoding failed")
                }
            } finally { bitmap.recycle() }
            return target.name
        } catch(e:Throwable) {
            target.delete()
            throw e
        } finally { tmp.delete() }
    }

    @Deprecated("Used for the system document/photo picker")
    override fun onActivityResult(requestCode:Int,resultCode:Int,data:Intent?) {
        super.onActivityResult(requestCode,resultCode,data)
        if(requestCode==backupSaveRequest||requestCode==backupOpenRequest) {
            val uri=data?.data
            if(resultCode!=Activity.RESULT_OK||uri==null) {
                pendingBackupSource?.delete()
                finishBackup(if(requestCode==backupSaveRequest) false else null)
                return
            }
            if(requestCode==backupSaveRequest) writeBackup(uri) else readBackup(uri)
            return
        }
        if(requestCode!=photoRequest)return
        val result=pendingPhoto ?:return
        val uri=data?.data
        if(resultCode!=Activity.RESULT_OK||uri==null) {
            pendingPhoto=null;result.success(null);return
        }
        Thread {
            try {
                val file=importPhoto(uri)
                runOnUiThread { pendingPhoto=null;result.success(file) }
            } catch(e:Throwable) {
                runOnUiThread { pendingPhoto=null;result.error("PHOTO_IMPORT","Could not open or save the selected image",null) }
            }
        }.start()
    }
    private var keyboardWasVisible = false
    private var keyboardObserver: ViewTreeObserver.OnGlobalLayoutListener? = null

    // Only the operating system navigation bar is hidden. Status bar and all
    // Flutter tab destinations remain usable. Transient swipe reveals are
    // handled by Android. Let the keyboard show its normal system controls.
    private fun hideSystemNavigation() {
        val decor = window.decorView
        val insets = ViewCompat.getRootWindowInsets(decor)
        if (insets?.isVisible(WindowInsetsCompat.Type.ime()) == true) return
        WindowCompat.getInsetsController(window, decor).apply {
            systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            hide(WindowInsetsCompat.Type.navigationBars())
        }
    }

    override fun onPostResume() {
        super.onPostResume()
        JourneyNotifications.appForeground(this, true)
        window.decorView.post { hideSystemNavigation() }
        if (keyboardObserver == null) {
            keyboardObserver = ViewTreeObserver.OnGlobalLayoutListener {
                val insets = ViewCompat.getRootWindowInsets(window.decorView)
                val visible = insets?.isVisible(WindowInsetsCompat.Type.ime()) == true
                if (keyboardWasVisible && !visible) {
                    window.decorView.post { if (hasWindowFocus()) hideSystemNavigation() }
                }
                keyboardWasVisible = visible
            }
            keyboardObserver?.let { window.decorView.viewTreeObserver.addOnGlobalLayoutListener(it) }
        }
    }

    override fun onPause() {
        JourneyNotifications.appForeground(this, false)
        super.onPause()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) window.decorView.post { hideSystemNavigation() }
    }

    override fun onDestroy() {
        keyboardObserver?.let {
            if (window.decorView.viewTreeObserver.isAlive) {
                window.decorView.viewTreeObserver.removeOnGlobalLayoutListener(it)
            }
        }
        keyboardObserver = null
        super.onDestroy()
    }
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.action == JourneyOpen.ACTION)
            journeyOpenChannel?.invokeMethod("notificationOpened", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        journeyOpenChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "com.mitora.mama_journey/engagement_navigation").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "takeDestination") result.success(JourneyOpen.consume(intent))
                else result.notImplemented()
            }
        }
        // Android 13+ remembers the splash theme for the next cold start, so
        // the system splash follows the palette the user picked.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mitora.mama_journey/appearance").setMethodCallHandler { call, result ->
            if (call.method != "setSplash") { result.notImplemented(); return@setMethodCallHandler }
            if (Build.VERSION.SDK_INT < 33) { result.success(false); return@setMethodCallHandler }
            val id = call.argument<String>("palette") ?: "lavender"
            val style = when (id) {
                "forest" -> R.style.LaunchTheme_forest
                "terracotta" -> R.style.LaunchTheme_terracotta
                "tide" -> R.style.LaunchTheme_tide
                "washi" -> R.style.LaunchTheme_washi
                else -> R.style.LaunchTheme
            }
            try {
                splashScreen.setSplashScreenTheme(style)
                result.success(true)
            } catch (_: Throwable) { result.success(false) }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mitora.mama_journey/companion").setMethodCallHandler { call, result ->
            if (call.method != "openPeriodStore") { result.notImplemented(); return@setMethodCallHandler }
            val target = call.argument<String>("package")
            val valid = target != null && Regex("^[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+\$").matches(target)
            if (!valid || target == packageName) { result.success(false); return@setMethodCallHandler }
            try {
                val market = Uri.parse("market://details").buildUpon().appendQueryParameter("id", target).build()
                val intent = Intent(Intent.ACTION_VIEW, market).setPackage("com.android.vending")
                startActivity(intent)
                result.success(true)
            } catch (_: Exception) {
                try {
                    val web = Uri.parse("https://play.google.com/store/apps/details").buildUpon().appendQueryParameter("id", target).build()
                    startActivity(Intent(Intent.ACTION_VIEW, web))
                    result.success(true)
                } catch (_: Exception) { result.success(false) }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mitora.mama_journey/photos").setMethodCallHandler { call,result ->
            when(call.method) {
                "directory" -> result.success(photoDirectory().absolutePath)
                "pick" -> {
                    if(pendingPhoto!=null) { result.error("PHOTO_BUSY","Picker already open",null);return@setMethodCallHandler }
                    pendingPhoto=result
                    try {
                        val intent=Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type="image/*"
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        startActivityForResult(intent,photoRequest)
                    } catch(e:Exception) { pendingPhoto=null;result.error("PHOTO_PICK","Photo picker unavailable",null) }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mitora.mama_journey/backup").setMethodCallHandler { call, result ->
            when (call.method) {
                "workDir" -> {
                    if (pendingBackup == null) backupDirectory().listFiles()?.forEach { it.deleteRecursively() }
                    result.success(backupDirectory().absolutePath)
                }
                "save" -> {
                    val path = call.argument<String>("path")
                    val name = call.argument<String>("fileName") ?: "mama-journey.mamabackup"
                    val source = path?.let(::File)
                    if (pendingBackup != null || source == null || !source.exists() ||
                        source.parentFile?.canonicalPath != backupDirectory().canonicalPath) {
                        result.error("BACKUP_BUSY", "Backup unavailable", null); return@setMethodCallHandler
                    }
                    pendingBackup = result
                    pendingBackupSource = source
                    pendingBackupPassword = call.argument<String>("password")
                    try {
                        startActivityForResult(Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/octet-stream"
                            putExtra(Intent.EXTRA_TITLE, name)
                        }, backupSaveRequest)
                    } catch (_: Exception) { source.delete(); failBackup("BACKUP_PICKER") }
                }
                "open" -> {
                    if (pendingBackup != null) { result.error("BACKUP_BUSY", "Picker already open", null); return@setMethodCallHandler }
                    pendingBackup = result
                    try {
                        startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                        }, backupOpenRequest)
                    } catch (_: Exception) { failBackup("BACKUP_PICKER") }
                }
                "decrypt" -> {
                    val source = call.argument<String>("path")?.let(::File)
                    val password = call.argument<String>("password") ?: ""
                    if (source == null || source.parentFile?.canonicalPath != backupDirectory().canonicalPath) {
                        result.error("BACKUP_READ", "Invalid file", null); return@setMethodCallHandler
                    }
                    Thread {
                        val target = File(backupDirectory(), "decrypted.gz")
                        try {
                            BackupCrypto.decrypt(source, target, password)
                            source.delete()
                            runOnUiThread { result.success(target.absolutePath) }
                        } catch (_: BackupCrypto.WrongPassword) {
                            runOnUiThread { result.error("WRONG_PASSWORD", "Wrong password", null) }
                        } catch (_: Throwable) {
                            target.delete()
                            runOnUiThread { result.error("BACKUP_CORRUPT", "Invalid backup", null) }
                        }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mitora.mama_journey/security").setMethodCallHandler { call, result ->
            when (call.method) {
                "biometricAvailable" -> result.success(biometricAvailable())
                "authenticate" -> authenticate(
                    call.argument<String>("title") ?: "",
                    call.argument<String>("subtitle") ?: "",
                    call.argument<String>("cancel") ?: "Cancel",
                    result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mitora.mama_journey/reminders").setMethodCallHandler { call, result ->
            when (call.method) {
                "permission" -> {
                    if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                        if (pendingPermission != null) { result.success(false); return@setMethodCallHandler }
                        pendingPermission = result
                        markPermissionRequest()
                        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 2201)
                    } else result.success(JourneyNotifications.allowed(this))
                }
                "status" -> result.success(JourneyNotifications.allowed(this))
                "permissionState" -> result.success(notificationPermissionState())
                "test" -> result.success(JourneyNotifications.test(this, call.argument<String>("message") ?: ""))
                "openSettings" -> {
                    try {
                        val intent = if (Build.VERSION.SDK_INT >= 26) Intent(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                            putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, packageName)
                        } else Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
                        startActivity(intent)
                        result.success(true)
                    } catch (_: Exception) { result.success(false) }
                }
                "setAppointmentGate" -> {
                    AppReminders.setGate(this, call.argument<Boolean>("enabled") ?: true)
                    result.success(true)
                }
                "replaceRecurring" -> {
                    val raw = call.argument<List<*>>("alerts")
                    result.success(raw != null && JourneyNotifications.replace(this,raw))
                }
                "schedule" -> {
                    val id = call.argument<String>("id")
                    val time = call.argument<Number>("time")?.toLong()
                    if (id == null || time == null) result.success(false)
                    else result.success(AppReminders.schedule(this,id,time,call.argument<Boolean>("english") ?: false))
                }
                "cancel" -> { call.argument<String>("id")?.let { AppReminders.cancel(this,it) }; result.success(null) }
                else -> result.notImplemented()
            }
        }
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 2201) {
            recordPermissionResult(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
            pendingPermission?.success(JourneyNotifications.allowed(this)); pendingPermission = null
        }
    }

    // --- Notification permission state (see docs/permission-flow.md) ---
    // Android never says "permanently denied" directly. We combine
    // shouldShowRequestPermissionRationale with what we remember about our own
    // requests: rationale is true only after exactly one "Don't allow"; it is
    // false both before the first request and after the system stops asking.
    private fun permissionPrefs() = getSharedPreferences("mama_permission_state", Context.MODE_PRIVATE)
    private var requestStartedAt = 0L
    private var rationaleBeforeRequest = false

    private fun markPermissionRequest() {
        if (Build.VERSION.SDK_INT < 33) return
        requestStartedAt = android.os.SystemClock.elapsedRealtime()
        rationaleBeforeRequest = shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)
        permissionPrefs().edit().putBoolean("notifications_asked", true).apply()
    }

    private fun recordPermissionResult(granted: Boolean) {
        if (Build.VERSION.SDK_INT < 33) return
        val prefs = permissionPrefs().edit()
        if (granted) {
            prefs.remove("notifications_asked").remove("notifications_blocked").apply()
            return
        }
        val rationaleNow = shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)
        val elapsed = android.os.SystemClock.elapsedRealtime() - requestStartedAt
        when {
            // Denied without a dialog: the system has stopped asking.
            elapsed in 0L..350L && !rationaleNow -> prefs.putBoolean("notifications_blocked", true)
            // Second "Don't allow": rationale flips from true to false.
            rationaleBeforeRequest && !rationaleNow -> prefs.putBoolean("notifications_blocked", true)
            // First request dismissed (back / tap outside): it does not count.
            !rationaleBeforeRequest && !rationaleNow -> prefs.remove("notifications_asked")
            else -> {}
        }
        prefs.apply()
    }

    /** {state: granted|canAsk|blocked, rationale: Boolean} */
    private fun notificationPermissionState(): Map<String, Any> {
        fun out(state: String, rationale: Boolean = false) = mapOf("state" to state, "rationale" to rationale)
        if (Build.VERSION.SDK_INT < 33) {
            // No runtime permission: only the app's settings switch can block delivery.
            return out(if (JourneyNotifications.allowed(this)) "granted" else "blocked")
        }
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
            return out(if (JourneyNotifications.allowed(this)) "granted" else "blocked")
        }
        if (shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)) return out("canAsk", true)
        val prefs = permissionPrefs()
        if (prefs.getBoolean("notifications_blocked", false) || prefs.getBoolean("notifications_asked", false)) return out("blocked")
        return out("canAsk")
    }
}

object AppReminders {
    const val CHANNEL = "prenatal_appointments"
    private const val PREFS = "mama_native_reminders"
    fun enabled(c: Context): Boolean {
        val nm = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 33 && c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return false
        if (Build.VERSION.SDK_INT >= 24 && !nm.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = nm.getNotificationChannel(CHANNEL)
            if (channel != null && channel.importance == NotificationManager.IMPORTANCE_NONE) return false
        }
        return true
    }
    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    private fun gatePrefs(c: Context) = c.getSharedPreferences("mama_notification_gate", Context.MODE_PRIVATE)
    private fun gate(c: Context) = gatePrefs(c).getBoolean("appointments",true)
    fun setGate(c:Context, enabled:Boolean) {
        gatePrefs(c).edit().putBoolean("appointments",enabled).apply()
        if (!enabled) for (id in prefs(c).all.keys.toList()) cancel(c,id)
    }
    private fun intent(c: Context, id: String, english: Boolean=false): PendingIntent {
        val i = Intent(c, AppointmentReceiver::class.java).apply {
            action = "com.mitora.mama_journey.APPOINTMENT"
            data = Uri.parse("mama://reminder/" + Uri.encode(id))
            putExtra("id",id)
            putExtra("english",english)
        }
        return PendingIntent.getBroadcast(c,0,i,PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }
    fun schedule(c: Context,id: String,time: Long,english: Boolean): Boolean {
        if (time <= System.currentTimeMillis() || !gate(c) || !enabled(c)) return false
        return try {
            val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pi = intent(c,id,english)
            // Inexact, power-aware reminders. No exact alarm privilege.
            if (Build.VERSION.SDK_INT >= 23) am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP,time,pi)
            else am.set(AlarmManager.RTC_WAKEUP,time,pi)
            prefs(c).edit().putString(id,"$time,${if(english) 1 else 0}").apply()
            true
        } catch (_: Exception) {false}
    }
    fun cancel(c:Context,id:String){
        (c.getSystemService(Context.ALARM_SERVICE) as AlarmManager).cancel(intent(c,id))
        prefs(c).edit().remove(id).apply()
    }
    fun restore(c:Context){
        if (!gate(c)) return
        for ((id,raw) in prefs(c).all) {
            val parts=(raw as? String)?.split(",") ?: continue
            val time=parts.firstOrNull()?.toLongOrNull() ?: continue
            if(time>System.currentTimeMillis())schedule(c,id,time,parts.getOrNull(1)=="1")
            else prefs(c).edit().remove(id).apply()
        }
    }
    fun notify(c:Context,id:String,english:Boolean){
        prefs(c).edit().remove(id).apply()
        if(!gate(c) || !enabled(c))return
        val nm=c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if(Build.VERSION.SDK_INT>=26)nm.createNotificationChannel(NotificationChannel(CHANNEL,"Appointment reminders",NotificationManager.IMPORTANCE_DEFAULT))
        val open=JourneyOpen.pending(c,"appointments","appointment")
        val builder=if(Build.VERSION.SDK_INT>=26)Notification.Builder(c,CHANNEL) else Notification.Builder(c)
        NotificationBrand.apply(c, builder)
            .setContentTitle("Mamá Journey")
            .setContentText(if(english)"You have an upcoming appointment. Open your calendar." else "Bạn có lịch hẹn sắp tới. Mở lịch để xem.")
            .setContentIntent(open).setAutoCancel(true).setVisibility(Notification.VISIBILITY_PRIVATE)
        try{nm.notify(id,1,builder.build())}catch(_:SecurityException){}
    }
}
class AppointmentReceiver:BroadcastReceiver(){
    override fun onReceive(context:Context,intent:Intent){
        if(intent.action=="com.mitora.mama_journey.APPOINTMENT"){
            val id=intent.getStringExtra("id")?:return
            AppReminders.notify(context,id,intent.getBooleanExtra("english",false))
        }
    }
}
class ReminderBootReceiver:BroadcastReceiver(){
    override fun onReceive(context:Context,intent:Intent){
        if (intent.action in setOf(Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED)) {
            AppReminders.restore(context)
            JourneyNotifications.restore(context)
        }
    }
}
