# CHAPTER 9: SYSTEM DESIGN

## 9.1 Introduction
The design layer of FloodGuard Connect translates the high-level UML concepts delineated in Chapter 8 into a specialized implementation framework. Modern cloud architectures mandate an uncoupling of the frontend visualization interface from backend storage policies to ensure modularity. This separation of concerns allows developers to radically alter UI components without risking database contamination.

## 9.2 Architecture Topology (Deployment)

![System Architecture](../../smfm%20img/02_SystemArchitecture_Diagram.png)
![Deployment Diagram](../../smfm%20img/10_Deployment_Diagram.png)

_Figure 9.1 & 9.2: Architecture and Deployment_  
The system occupies three primary tiers:
1. **Client End Devices**: The user's DOM (Document Object Model) generated via React. It handles localized state mapping (react-leaflet).
2. **Edge Network & API Tier**: A Vercel deployment of the Next.js `app/` directory establishing the Server-Side Rendered (SSR) routes and Server Actions governing the Genkit API.
3. **Data Persistance / Cloud Platform**: The core Firebase suite. Operating via websockets, it continually pushes changes back down the pipeline through React Hooks (`useCollection`, `useDoc`).

## 9.3 Database Schema (Firestore NoSQL)
Unlike traditional relational databases (MySQL, PostgreSQL) which require rigid table joins parsing complex rescue logs, Cloud Firestore employs a Document-Collection model. This drastically lowers read-latencies.

**Collection: `users`**
Responsible for Admin and Rescue-Team profiles. (Citizens are ephemeral and do not require accounts, removing rescue friction).
- `uid` (String): Primary ID mirrored from Firebase Auth.
- `role` (String): E.g., 'ADMIN' or 'RESCUE_TEAM'.
- `email` (String): Identifier.
- `name` (String): Display name of the unit (e.g., 'Alpha Boat 1').
- `isActive` (Boolean): Determines login authorization.

**Collection: `tickets`**
The primary payload struct representing discrete disaster sites.
- `id` (String): Auto-generated unique hash.
- `reporterId` (String): Internal hash linking identical multi-reports.
- `location`: Map Object containing `lat` (Float) and `lng` (Float).
- `emergencyType` (String): Categorization label (e.g., Trapped, Injured).
- `people` (Number): Scale of the crisis. 
- `notes` (String): Contextual plain-text.
- `images` (Array): URLs referencing Firebase Storage blob paths.
- `priority` (String): **Critical, High, Medium, Low**. Automatically injected by AI.
- `reasoning` (String): 1-2 sentence justification by AI explaining *why* it chose the priority.
- `status` (String): **Pending, Assigned, Rescuing, Closed**.
- `assignedTeamId` (String): Nullable reference linking back to a rescue boat uid.
- `timestamp` (Timestamp): Creation date.

**Collection: `teams`**
Real-time tracking structures.
- `id` (String): Primary key.
- `currentLocation`: Map Object displaying the boat's live latitude/longitude.
- `vehicleType` (String): 'Motorboat', 'Helicopter', 'Dinghy'.
- `capacity` (Number): Remaining operational spots.

## 9.4 User Interface Design Principles
The interface emphasizes **premium accessibility**. The `Inter` font is utilized for unparalleled legibility in high-sunlight or rain scenarios. Colors communicate critical status implicitly: a palette shift from neutral blues to high-alert crimson occurs instantly when the AI dictates a `Critical` situation. Complex multi-step forms are avoided; the citizen UI is vertically compressed into a single scrolled page maximizing immediate action.
