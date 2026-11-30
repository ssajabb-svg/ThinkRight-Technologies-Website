ThinkRight Azan Clock for iPhone and iPad - v1.9.9 (build 199)
================================================================
WHAT CHANGED: 5 languages + language button, Wi-Fi / Mobile data / No internet badge,
Calgary calculation, Dua Imam-e-Zamana (AJTF) with 3 reciters.

SEND IT TO TESTFLIGHT (through GitHub and Codemagic)
1. Open your GitHub repository "thinkright-azan-ios" in the browser.
2. Upload these files to the same places (GitHub: open the folder > "Add file" >
   "Upload files" > drag the files in > "Commit changes"):
     ThinkRightAzanClock/Web/AzanClock.html
     ThinkRightAzanClock/Web/duas/zamanamehdavi.m4a      (new)
     ThinkRightAzanClock/Web/duas/zamanarahbar.m4a       (new)
     ThinkRightAzanClock/Web/duas/zamanakarbala.m4a      (new)
     ThinkRightAzanClock/Bridge.swift                     (mobile data)
     ThinkRightAzanClock/ClockViewController.swift        (version 1.9.9)
     ThinkRightAzanClock.xcodeproj/project.pbxproj        (version 1.9.9, build 199)
   If you uploaded files named zamana_mehdavi / zamana_rahbar / zamana_karbala before,
   delete those 3 (they are no longer used).
3. Open Codemagic and start a new build. It sends 1.9.9 to TestFlight.
4. On the iPhone: open TestFlight > Azan Clock > Update.

NOTE: the 3 Dua Imam-e-Zamana recordings are for testing only. Replace them with
recordings we have permission to use before the clock is made public.
