package com.AndroidQuartz.church_admin;

import android.os.ParcelFileDescriptor;
import androidx.test.platform.app.InstrumentationRegistry;
import java.io.IOException;
import java.io.InputStream;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.junit.runners.Parameterized;
import org.junit.runners.Parameterized.Parameters;
import pl.leancode.patrol.PatrolJUnitRunner;

@RunWith(Parameterized.class)
public class MainActivityTest {
    @Parameters(name = "{0}")
    public static Object[] testCases() {
        PatrolJUnitRunner instrumentation = (PatrolJUnitRunner) InstrumentationRegistry.getInstrumentation();
        denyNotificationsUpFront(instrumentation);
        instrumentation.setUp(MainActivity.class);
        instrumentation.waitForPatrolAppService();
        return instrumentation.listDartTests();
    }

    /**
     * Android asks for notification permission at sign-in rather than at startup, after
     * E2eApp has stopped dismissing prompts. A prompt left open keeps the next test's
     * launch from reaching MainActivity, so it is answered with "deny" before the app
     * runs, as E2eApp answers it on iOS.
     */
    private static void denyNotificationsUpFront(PatrolJUnitRunner instrumentation) {
        String command = "pm set-permission-flags " + instrumentation.getTargetContext().getPackageName()
                + " android.permission.POST_NOTIFICATIONS user-set user-fixed";
        try (InputStream output = new ParcelFileDescriptor.AutoCloseInputStream(
                instrumentation.getUiAutomation().executeShellCommand(command))) {
            while (output.read() != -1) {
            }
        } catch (IOException e) {
            throw new RuntimeException("Could not deny notification permission", e);
        }
    }

    public MainActivityTest(String dartTestName) {
        this.dartTestName = dartTestName;
    }

    private final String dartTestName;

    @Test
    public void runDartTest() {
        PatrolJUnitRunner instrumentation = (PatrolJUnitRunner) InstrumentationRegistry.getInstrumentation();
        instrumentation.runDartTest(dartTestName);
    }
}
