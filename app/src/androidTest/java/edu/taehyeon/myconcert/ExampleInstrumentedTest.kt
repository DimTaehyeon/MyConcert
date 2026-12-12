package edu.taehyeon.myconcert

import androidx.test.platform.app.InstrumentationRegistry
import androidx.test.ext.junit.runners.AndroidJUnit4

import org.junit.Test
import org.junit.runner.RunWith

import org.junit.Assert.*

/**
 * Android 기기에서 실행하는 계측 테스트
 *
 * 자세한 내용은 [테스트 문서](http://d.android.com/tools/testing) 참조
 */
@RunWith(AndroidJUnit4::class)
class ExampleInstrumentedTest {
    @Test
    fun useAppContext() {
        // 테스트 대상 앱의 컨텍스트 조회
        val appContext = InstrumentationRegistry.getInstrumentation().targetContext
        assertEquals("edu.taehyeon.myconcert", appContext.packageName)
    }
}