@file:OptIn(ExperimentalForeignApi::class, BetaInteropApi::class)

package com.example.pocket.kmp

import androidx.compose.runtime.Composable
import androidx.compose.ui.window.ComposeUIViewController
import kotlinx.cinterop.BetaInteropApi
import kotlinx.cinterop.ExperimentalForeignApi
import platform.Foundation.NSApplicationSupportDirectory
import platform.Foundation.NSCalendar
import platform.Foundation.NSCalendarIdentifierGregorian
import platform.Foundation.NSCalendarUnitDay
import platform.Foundation.NSCalendarUnitHour
import platform.Foundation.NSCalendarUnitMinute
import platform.Foundation.NSCalendarUnitMonth
import platform.Foundation.NSCalendarUnitYear
import platform.Foundation.NSDate
import platform.Foundation.NSFileManager
import platform.Foundation.NSLog
import platform.Foundation.NSSearchPathForDirectoriesInDomains
import platform.Foundation.NSString
import platform.Foundation.NSUTF8StringEncoding
import platform.Foundation.NSUserDomainMask
import platform.Foundation.create
import platform.Foundation.stringWithContentsOfFile
import platform.Foundation.writeToFile
import platform.UIKit.UIViewController

private class IosStorage : Storage {
    private val directory =
        NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, true).first() as String
    private val path = "$directory/pocket.json"

    override fun read(): String? = NSString.stringWithContentsOfFile(path, NSUTF8StringEncoding, null)

    override fun write(text: String) {
        NSFileManager.defaultManager.createDirectoryAtPath(directory, true, null, null)
        // atomically = true writes a temporary file and renames it over the target.
        check(NSString.create(string = text).writeToFile(path, true, NSUTF8StringEncoding, null)) {
            "Could not write pocket.json"
        }
    }
}

private val store by lazy { Store(IosStorage()) }

fun MainViewController(): UIViewController = ComposeUIViewController {
    PocketApp(store) { NSLog("POCKET_READY") }
}

actual fun now(): Moment {
    // Gregorian on purpose: the phone may be set to another calendar.
    val calendar = NSCalendar(calendarIdentifier = NSCalendarIdentifierGregorian)
    val c = calendar.components(
        NSCalendarUnitYear or NSCalendarUnitMonth or NSCalendarUnitDay or
            NSCalendarUnitHour or NSCalendarUnitMinute,
        fromDate = NSDate(),
    )
    val day = daysFromCivil(c.year.toInt(), c.month.toInt(), c.day.toInt())
    return Moment(day, (c.hour * 60 + c.minute).toInt())
}

@Composable
actual fun SystemBack(enabled: Boolean, onBack: () -> Unit) = Unit
