# LearnTogether: Application Flow & Navigation

## 1. Complete Application Flow Chart

```mermaid
graph TD
    %% Entry Phase
    Start((App Launch)) --> Splash[Splash Screen]
    Splash --> Onb[Onboarding Screens]
    Onb --> Welcome{Welcome Screen}
    
    %% Auth Phase
    Welcome -->|New User| Signup[Signup Screen]
    Welcome -->|Existing User| Login[Login Screen]
    Signup --> OTP[OTP Verification]
    OTP --> Success[Success Screen]
    Login --> Home[Home Dashboard]
    Success --> Home
    
    %% Main Navigation (Tabs)
    Home --> Nav{Bottom Navigation}
    
    %% Home Tab Flow
    Nav --> Tab1[Home Tab]
    Tab1 --> Quick1[Create Room]
    Tab1 --> Quick2[Join Room]
    Tab1 --> Quick3[Upload Notes]
    Tab1 --> Quick4[Focus Mode]
    
    %% Messages Tab Flow
    Nav --> Tab2[Messages Tab]
    Tab2 --> Direct[Direct Chats]
    Tab2 --> Groups[Group Chats]
    Direct --> ChatScreen[Chat Window]
    Groups --> ChatScreen
    
    %% Meetings Tab Flow
    Nav --> Tab3[Meetings Tab]
    Tab3 --> Upcoming[Upcoming Sessions]
    Tab3 --> Calendar[Monthly Calendar]
    Tab3 --> NewMeet[Schedule Meeting]
    Upcoming --> JoinMeet[Join Session]
    
    %% Profile Tab Flow
    Nav --> Tab4[Profile Tab]
    Tab4 --> Stats[Study Statistics]
    Tab4 --> Weekly[Weekly Progress Graph]
    Tab4 --> Achiev[Achievements/Badges]
    Tab4 --> Sett[Settings & Logout]
    
    %% Actions
    Quick4 --> FocusTimer[Focus Timer Screen]
    Quick3 --> FilePicker[File Picker]
    Quick1 --> Form[Room Details Form]
```

---

## 2. App Entry Flow (Suruvat)

1.  **Splash Screen**: 
    - App open kelyavar sarvat aadhi logo ani ek smooth animation diste.
2.  **Onboarding Screen**: 
    - Navin users sathi app che mukhya features (Study together, Share resources, Track progress) samjavle jatat.
3.  **Auth Screen (Login/Signup)**: 
    - User tyacha email ani password vaporun login karu shakto kiva navin account (Signup) banavu shakto.
4.  **Verification Screen**: 
    - Signup kelyavar user la tyachya email/phone var ek OTP yeto jo ithe enter karaycha asato.
5.  **Success Screen**: 
    - Verification purn kelyavar ek "Success" animation diste ani user direct Home Screen var jato.

---

## 2. Main Navigation (Bottom Bar)

Home Screen var gelyavar user la khali 4 tabs distat:

### Tab 1: Home Dashboard (Mukhya Screen)
- **Top Section**: Ithe user chi "Daily Study Goal" progress diste.
- **Quick Actions**: 
    - `Create Room`: Navin study room banavne.
    - `Join Room`: Dusryanchya room madhe samil hone.
    - `Upload Notes`: Abhyasache sahitya upload karne.
    - `Focus Mode`: Pomodoro timer chalu karne.
- **Upcoming Sessions**: Pudhil 24 tasat honarya abhyasachya sessions chi list.
- **Study Partners**: Onilne aslele mitra jyanche sobat tumhi connect hou shakta.

### Tab 2: Messages (Chatting)
- **Direct Chats**: Ek-mekanshi khazgi bolnyasathi.
- **Groups**: Jay study rooms madhe tumhi aahat, tyanche group chats ithe distat.
- **Search**: Junya chats shoanyasathi.

### Tab 3: Meetings (Video/Audio Sessions)
- **Upcoming Tab**: Tavarchya meetings chi list ani "Join" button.
- **Calendar Tab**: Purn mahinyatlya meetings cha schedule calendar var disto.
- **Create Meeting**: Floating button varun navin meeting schedule karta yete.

### Tab 4: Profile (Swa-mahitii)
- **User Bio**: User che naav, bio ani subjects.
- **Statistics**: Kiti tas abhyas kela, kiti sessions purn kelya yacha data.
- **Weekly Progress**: Ek sundar graph jyavarun user tyacha weekly abhyas pahu shakto.
- **Achievements**: Jinkलेले badges ani milestones ithe distat.

---

## 3. Core Feature Workflows (Kase kam karte?)

### Case A: Study Room banavne aani abhyas karne
1. User `Create Room` button dabto.
2. Room che naav, subject ani description bharto.
3. Room tayar kelyavar tyacha ek automatic chat group banto.
4. Room madhe aslele sarv lok ekatra yeun `Meetings` section madhun video call join karu shaktat.

### Case B: Focus Mode vaporne
1. Home screen varun `Focus Mode` select karne.
2. 25 minitacha abhyas ani 5 minitacha break (Pomodoro) timer chalu karne.
3. Session samplyavar stats Profile screen var update hotat.

---

## 4. Flow Summary Table

| Action | Resulting Screen | Purpose |
| :--- | :--- | :--- |
| **App Launch** | Splash -> Onboarding | Introduction |
| **Auth** | Login -> OTP -> Success | Security & Identity |
| **Home Tap** | Home Dashboard | Main Hub / Quick Actions |
| **Chat Tap** | Messages | Collaboration |
| **Meeting Tap** | Meetings / Calendar | Synchronous Learning |
| **Profile Tap** | Profile / Stats | Personal Growth |
