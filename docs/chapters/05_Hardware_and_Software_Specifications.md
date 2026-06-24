# CHAPTER 5: SOFTWARE AND HARDWARE SPECIFICATIONS

## 5.1 Introduction
The FloodGuard Connect system is engineered as a progressive web application (PWA) operating on a modern serverless stack. To ensure deterministic performance during catastrophic load scaling, it eschews traditional monolithic virtual machines in favor of elastic managed services. The specifications outlined below define the computational baselines necessary to deploy, maintain, and utilize the architectural pipelines established by the developers.

## 5.2 Hardware Specifications

### 5.2.1 Server-Side Infrastructure
Because the backend is offloaded to managed edge environments, there is no physical on-premise hardware requirement for deployment hosting.
- **Cloud Provider Requirements**: Vercel Edge Network for Next.js SSR functions.
- **Database Compute**: Google Cloud Platform (GCP) distributed node mesh backing Firebase Firestore and Firebase Storage. The system scales compute resources elastically in absolute milliseconds corresponding to traffic requirements.

### 5.2.2 Client-Side (User Environment)
The hardware footprint required for end-users is minimal to ensure accessibility across disparate economic realities.

**Citizen Hardware:**
- **Device Type**: Any internet-capable smartphone (Android, iOS) or computer.
- **Processor**: 1.2 GHz dual-core or better.
- **Memory (RAM)**: Minimum 1 GB.
- **Sensors**: Active internal GPS/GLONASS antenna.
- **Network**: Cellular data (3G/4G/5G) or active Wi-Fi connection.

**Rescue Team & Admin Command Center:**
- **Device Type**: Waterproof field tablets (e.g., iPad, Galaxy Tab Active) or desktop workstation.
- **Processor**: Octa-core processor or intel i5 equivalent.
- **Memory (RAM)**: 4 GB minimum to handle dynamic Leaflet vector tile updates.
- **Display**: 10" minimum screen size recommended to interact accurately with dense map markers.

## 5.3 Software Specifications

The application hinges strictly on current-generation JavaScript/TypeScript ecosystems. The integration guarantees high-security authentication alongside highly reactive DOM updates.

### 5.3.1 Core Technologies and Frameworks
- **Primary Language**: TypeScript (v5.0+). Ensures strong typing of NoSQL document structures (e.g., ITicket, IUser) eliminating runtime undefined errors.
- **Frontend Engine**: Next.js 15 App Router. Utilized for robust routing policies and built-in optimization for critical rendering paths.
- **UI Library**: React 19. Utilizing highly concurrent rendering models for seamless visual transitions without page reloads.
- **Styling**: Tailwind CSS 3.4. Utility-first CSS framework coupled with **Radix UI** primitives and `shadcn/ui` components for an accessible, color-blind friendly interface.

### 5.3.2 Backend and Real-time Engines
- **Database**: Firebase Cloud Firestore (NoSQL). Chosen for its `onSnapshot` listener capabilities which push data to the client over WebSockets the instant a document changes in the cloud.
- **Authentication**: Firebase Auth supporting robust Email/Password and OAuth flows isolating roles via Custom Claims (Admin, User, Team).
- **Blob Storage**: Firebase Storage for handling Base64 and raw image payload uploads representing the disaster environment.

### 5.3.3 Artificial Intelligence Tools
- **Orchestrator**: Google **Genkit 1.28.0**. A framework orchestrating generative AI workflows natively inside the TypeScript environment.
- **Foundation Model**: `gemini-1.5-pro` (via `@genkit-ai/google-genai`). Functions as the brain of the `assessTicketPriorityFlow`, transforming raw text arrays into programmatic JSON decisions based on strict semantic constraint prompting.

### 5.3.4 Geospatial Tools
- **Map Renderer**: Leaflet (v1.9.4) powered via `react-leaflet`.
- **Tile Proivder**: OpenStreetMap (OSM) standard tiles, serving as an un-metered, highly accurate global cartographic base layer.
