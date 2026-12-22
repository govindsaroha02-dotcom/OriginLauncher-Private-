# Bina Mac ke install kaise karein

Ye zip seedha iPhone me install nahi hogi. Pehle cloud Mac par .ipa banegi,
phir wo .ipa tumhari developer ID / certificate se sign karke install hogi.

## Step 1: GitHub par project upload karo
1. github.com par free account banao / login karo.
2. New repository banao, naam: OriginLauncher
3. Is folder ki saari files repo me upload karo
   (.github/workflows/build-unsigned-ipa.yml bhi zaroor jana chahiye).
   Dhyaan do: repo ke root me OriginLauncher.xcodeproj hona chahiye,
   kisi extra folder ke andar nahi.

## Step 2: Cloud Mac par .ipa banao
1. Repo me Actions tab kholo.
2. "Build unsigned IPA" workflow chuno, Run workflow dabao.
3. Khatm hone par Artifacts me se OriginLauncher-unsigned-ipa download karo.
   Uske andar OriginLauncher-unsigned.ipa milegi.

## Step 3: .ipa sign + install karo
Tumhare paas jo hai, us hisaab se ek chuno:

A) Developer certificate (.p12) + provisioning profile (.mobileprovision) hai:
   - iPhone par Feather / ESign / KSign jaise signer app me certificate import karo.
   - Unsigned .ipa import karke sign karo, phir Install dabao.
   - Certificate/password kisi ko mat bhejna.

B) Sirf Apple ID hai (free ya paid developer):
   - Windows PC hai toh Sideloadly ya AltServer se Apple ID se sign/install hota hai.
   - SideStore/AltStore bhi Apple ID se sign karte hain, lekin pehli baar
     setup ke liye aam taur par computer chahiye hota hai.
   - Free Apple ID wali app aam taur par 7 din me expire hoti hai,
     paid developer account se 1 saal chalti hai.

Install ke baad pehli baar:
Settings -> General -> VPN & Device Management -> apni ID/certificate -> Trust
