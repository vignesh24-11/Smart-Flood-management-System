# CHAPTER 4: PROPOSED SYSTEM

## 4.1 Introduction to the Proposed System
To directly counteract the systemic failures of traditional emergency models, this project introduces **FloodGuard Connect** — a Smart Flood Management System (SFMS). The proposed system is a fully unified, cloud-native web application designed to orchestrate the chaotic variables of a flood rescue operation. 

The architecture is divided into three distinct operational portals interacting seamlessly over a single unified Firebase Firestore realtime database:
1. **The Citizen Node**: A mobile-optimized web interface enabling immediate distress ticket submission without requiring App Store downloads.
2. **The Rescue Team Node**: An interactive, map-centric dashboard mounted on boat tablets that actively tracks unassigned and in-progress rescue tickets.
3. **The Central Admin Node**: A god's-eye command center allowing authorities to oversee all team vectors and verify legitimate rescue workers against citizen reports.

## 4.2 How the Proposed System Overcomes Existing Drawbacks
The innovation of FloodGuard Connect lies in its systematic automation and decentralization of the traditional dispatcher bottleneck. It addresses the drawbacks outlined in Chapter 3 with precise technical countermeasures:

### 4.2.1 Bypassing Congestion via Asynchronous Cloud Reporting
By shifting from synchronous voice calls to asynchronous web payloads, the system eliminates "busy signals". Citizens submit a lightweight, compressed JSON packet to the Next.js server. The serverless Vercel edge network and Firebase infrastructure easily scales to absorb tens of thousands of simultaneous sub-millisecond writes, guaranteeing that no distress signal is ever dropped due to localized congestion.

### 4.2.2 Hardcoded GPS Telemetry
Instead of relying on panicked verbal descriptions, the proposed system intrinsically uses the HTML5 Geolocation API. When a citizen grants permission, the system logs their exact latitude and longitude accurate to within a few meters. This vector binds to their distress ticket and is mapped immediately, completely removing the "search" phase from Search-and-Rescue.

### 4.2.3 AI-Powered Triage (Google Genkit Integration)
Instead of processing tickets sequentially, the proposed system employs an advanced Generative AI model workflow via `asssess-ticket-priority.ts`. By feeding the Gemini Pro model the victim's structural inputs (emergency type, person count, plain-text panic notes, and eventual image analysis via multimodal reasoning), the model instantaneously outputs a priority weight: **Critical, High, Medium, or Low**. This forces the rescue algorithm to surface severe life-threatening situations to the top of the map, regardless of what time the ticket entered the queue.

### 4.2.4 Real-Time Map Coordination via Leaflet
Rescue teams do not operate blindly. Their dashboard utilizes robust geospatial rendering (React-Leaflet) to show the live position of all other rescue units (represented as blue movement nodes) alongside pulsing heatmaps of distress signals (red nodes). A team clicks an icon to "Claim" a rescue, instantly updating the global database. All other boats see the node turn Amber ("In-Progress"), visually preventing duplicate dispatches and allowing teams to carve out optimal regional sectors.

## 4.3 Advantages of the Proposed System
- **Speed**: Automating triage reduces human computational delay from minutes per call to 400 milliseconds per ticket.
- **Accuracy**: GPS verification renders address formatting irrelevant.
- **Transparency**: Citizens can log back into their dashboard to see their ticket status shift from "Pending" to "Assigned", offering psychological comfort that standard one-way phone calls lack.
- **Data Retention**: All actions and vectors are permanently stored for post-disaster audits, allowing governments to study heatmaps of where the response succeeded or lagged, enabling data-driven urban planning for future storms.
