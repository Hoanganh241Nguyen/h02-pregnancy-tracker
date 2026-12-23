package com.mitora.mama_journey

import java.util.Calendar
import java.util.TimeZone

/** Run with the standalone Kotlin/JVM compiler; does not build an APK. */
fun main() {
    val vn = TimeZone.getTimeZone("Asia/Ho_Chi_Minh")
    val ny = TimeZone.getTimeZone("America/New_York")
    fun at(zone: TimeZone, y: Int, m: Int, d: Int, h: Int, minute: Int = 0) =
        Calendar.getInstance(zone).apply {
            clear()
            set(y, m - 1, d, h, minute)
        }.timeInMillis
    val due = at(vn, 2026, 12, 21, 20)
    val today = "2026-12-21"
    check(DailyJourneyPolicy.shouldSend(due,due,false,"","",vn))
    check(!DailyJourneyPolicy.shouldSend(due,due,true,"","",vn))
    check(!DailyJourneyPolicy.shouldSend(due,due,false,today,"",vn))
    check(!DailyJourneyPolicy.shouldSend(due,due,false,"",today,vn))
    check(!DailyJourneyPolicy.shouldSend(due,due-1,false,"","",vn))
    check(DailyJourneyPolicy.shouldSend(due,due+3_600_000L,false,"","",vn))
    check(!DailyJourneyPolicy.shouldSend(due,due+3_600_001L,false,"","",vn))
    val lateMidnight = at(vn,2026,12,21,23,45)
    check(!DailyJourneyPolicy.shouldSend(lateMidnight,lateMidnight+1_800_000,false,"","",vn))
    check(DailyJourneyPolicy.shouldSend(due,due,false,"2026-12-20","2026-12-20",vn))
    // Civil day rotation is stable within a day, advances once per day across DST,
    // and uses every variant over two weeks.
    val indices = (1..14).map { d ->
        val morning = at(vn,2026,12,d,8)
        val night = at(vn,2026,12,d,20)
        check(DailyJourneyPolicy.rotationIndex(morning,14,vn) == DailyJourneyPolicy.rotationIndex(night,14,vn))
        DailyJourneyPolicy.rotationIndex(night,14,vn)
    }
    check(indices.toSet().size == 14)
    check(DailyJourneyPolicy.rotationIndex(at(vn,2026,12,1,20),14,vn) ==
          DailyJourneyPolicy.rotationIndex(at(vn,2026,12,15,20),14,vn))
    val beforeDst = DailyJourneyPolicy.rotationIndex(at(ny,2026,3,7,20),14,ny)
    val afterDst = DailyJourneyPolicy.rotationIndex(at(ny,2026,3,8,20),14,ny)
    check(afterDst == (beforeDst + 1) % 14)
    check(DailyJourneyPolicy.day(due,vn) == today)
    check(DailyJourneyPolicy.day(at(vn,2026,12,22,0,30),ny) == today)
    println("PASS: daily policy; foreground, opened today, already delivered, early/late, midnight, time zone, DST, 14-day rotation")
}
