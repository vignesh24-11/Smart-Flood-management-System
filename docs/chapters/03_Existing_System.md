# CHAPTER 3: EXISTING SYSTEM

## 3.1 Overview of the Existing System
The traditional methodology for handling citizen distress during widespread flooding has remained largely stagnant for the past several decades. When a natural disaster strikes, affected individuals rely heavily on standard telecommunications infrastructure. The workflow typically involves a victim attempting to place an emergency phone call (such as 911 or local municipal disaster helplines) to a centralized dispatcher. If phone lines are functional, the human operator on the receiving end attempts to verbally acquire the victim’s location, the severity of the crisis, and the number of people trapped.

Simultaneously, local government bodies and volunteer organizations dispatch rescue boats and helicopters based on sequential priority logs or static printed maps indicating high-density residential zones. Social media platforms like Twitter or Facebook are often used informally by citizens broadcasting for help, triggering an unstructured response from volunteer civilian groups operating without a central command.

## 3.2 Drawbacks of the Existing System
Despite its historical ubiquity, the existing manual and helpline-based system fundamentally breaks down during a large-scale catastrophe. The system is hampered by the following critical flaws:

### 3.2.1 Catastrophic Network Congestion
Emergency call centers are staffed linearly; they have a hard ceiling on the number of simultaneous voices they can process. During a flood, call volumes predictably spike by 100x to 1000x normal rates. Once the queue is full, subsequent callers receive busy signals. This results in an immediate loss of life as critical cases cannot enter the system to be evaluated.

### 3.2.2 Lack of Precision Geographic Coordinates (GPS)
Human beings consistently struggle to verbally describe their location when their normal environment is submerged in murky water and street signs are inaccessible. "We are on the roof of a blue house near the main market" is an ambiguous descriptor. Rescue teams must waste critical fuel, time, and daylight performing grid searches to locate victims who could not provide a precise latitudinal/longitudinal vector.

### 3.2.3 The Generalization Gap of Sequential Queuing (No Triage)
In the existing system, tickets are processed strictly First-In, First-Out (FIFO). A call regarding a flooded basement (which is a property concern) might be placed ahead of a call regarding a pregnant woman trapped in rising water (a critical life-safety concern) simply because the basement call connected five seconds earlier. There is no automated, instantaneous triage logic applied globally across the entire disaster zone.

### 3.2.4 Decentralized and Blind Rescue Dispatch
Local rescue units—such as National Disaster Response Force (NDRF) boats or volunteer units—are frequently dispatched without live situational maps. A boat might navigate toward a distress call in Sector A, completely unaware that another unit is already 100 meters away handling it. This lack of a shared, real-time command dashboard leads to duplicate efforts and massive blind spots in the rescue coverage grid. 

### 3.2.5 Unverified Social Media Noise
When citizens inevitably turn to social media for help, the structured analysis is practically impossible. Malicious actors, news organizations retweeting old posts, and generalized panic create a signal-to-noise ratio that actively hinders professional dispatchers who attempt to extract actionable addresses from timelines.
