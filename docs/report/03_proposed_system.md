# CHAPTER 3: PROPOSED SYSTEM / METHODOLOGY

## 3.1 Architecture of the System

### 3.1.1 System Overview

FloodGuard Connect is architected as a cloud-native, three-tier web application following the principles of separation of concerns and event-driven reactive design. The system replaces monolithic server infrastructure with a fully elastic serverless deployment, ensuring that computational resources scale automatically in direct proportion to incoming disaster traffic without manual provisioning or capacity planning.

The architecture is organized around three distinct operational portals—Citizen, Rescue, and Admin—each consuming a shared Firebase Cloud Firestore real-time database through dedicated Next.js App Router pages. This shared-database, multi-portal architecture ensures that every action taken by any user (ticket creation, status update, notification broadcast) is instantly visible to all other authorized users globally.

### 3.1.2 Three-Tier Architecture

**Tier 1 — Client Presentation Layer (Browser DOM)**

The client tier runs entirely within the user's web browser as a React 19 single-page application rendered by Next.js 15. Each portal (Citizen at `/citizen`, Rescue at `/rescue`, Admin at `/admin`) is implemented as a dedicated Next.js page component utilizing client-side rendering (`'use client'` directive) for interactive elements and real-time data binding.

Key client-tier components include:
- **Landing Page** (`page.tsx`): Role selection gateway with Citizen Portal and Rescue Dashboard navigation cards
- **AuthGuard** (`AuthGuard.tsx`): Higher-order component enforcing role-based route protection, redirecting unauthorized users to appropriate login pages
- **Header** (`Header.tsx`): Unified navigation bar with role-aware styling, notification bell integration, profile links, and logout functionality
- **CreateTicketDialog** (`CreateTicketDialog.tsx`): Full-featured distress reporting form with embedded Leaflet map, GPS auto-detection, reverse geocoding via Nominatim API, emergency type classification, and Zod schema validation
- **NotificationBell** (`NotificationBell.tsx`): Real-time notification subscription panel with live Firestore listener, individual/bulk soft-delete, and select mode
- **SendNotificationDialog** (`SendNotificationDialog.tsx`): Broadcast composition interface with role-targeted delivery (citizen/rescue/all) and notification type classification

The client tier also integrates React-Leaflet map components dynamically imported via Next.js `dynamic()` to prevent server-side rendering failures (Leaflet requires the browser `window` object).

**Tier 2 — Edge Network & API Layer (Vercel + Genkit)**

The middle tier comprises two distinct processing paths:

1. **Next.js Server Actions**: The Next.js App Router serves as the primary routing engine. Server-side rendered pages handle initial HTML generation, while client components manage interactive state. The `'use server'` directive on the AI triage module (`assess-ticket-priority.ts`) enables secure server-side execution of the Genkit AI flow.

2. **Genkit AI Pipeline**: Google Genkit 1.28.0 orchestrates the generative AI workflow. The `assessTicketPriorityFlow` defines a structured pipeline with explicit Zod input/output schemas that force the Gemini 2.5 Flash model to return deterministic JSON containing exactly a priority enum and reasoning string. The Genkit configuration (`genkit.ts`) initializes the Google AI plugin with the `gemini-2.5-flash` model specification.

**Tier 3 — Data Persistence Layer (Firebase Cloud Platform)**

The data tier leverages three Firebase services:

1. **Cloud Firestore**: Document-collection NoSQL database serving as the single source of truth for all application state. Three primary collections—`users`, `emergency_tickets`, and `notifications`—store all operational data with real-time `onSnapshot` listeners pushing changes to connected clients via WebSocket connections.

2. **Firebase Authentication**: Manages user identity with email/password authentication for all three roles. Citizen and Rescue registrations create corresponding Firestore user documents; Admin identity is bootstrapped via the `ensureAdminDocument()` function that creates both a user document and an admin marker document for security rule evaluation.

3. **Firebase Storage**: Handles binary blob uploads for distress ticket media attachments (photos/videos of flood conditions).

### 3.1.3 Database Schema Design

**Collection: `users`**

| Field | Type | Description |
|-------|------|-------------|
| `uid` | String | Primary key mirrored from Firebase Auth |
| `email` | String | User email address |
| `name` | String | Display name (e.g., "Alpha Boat 1") |
| `role` | String | Enum: `citizen`, `rescue`, `admin` |
| `status` | String | `active`, `pending`, `approved`, `rejected` |
| `phone` | String (optional) | Contact phone number |
| `address` | String (optional) | Citizen address (for citizen role) |
| `teamName` | String (optional) | Team identifier (for rescue role) |
| `createdAt` | Timestamp | Server-generated creation timestamp |

**Collection: `emergency_tickets`**

| Field | Type | Description |
|-------|------|-------------|
| `id` | String | Auto-generated document ID |
| `userId` | String | Creator's Firebase Auth UID |
| `userName` | String | Creator's display name |
| `emergencyType` | String | Enum: Trapped, Injured, Medical emergency, Food/Water shortage, Elderly/Child rescue, Other |
| `numberOfPeople` | Number | Count of affected individuals |
| `notes` | String | Free-text contextual description |
| `priority` | String | AI-assigned: Critical, High, Medium, Low |
| `status` | String | Lifecycle: pending → accepted → en_route → reached → completed |
| `location.address` | String | Reverse-geocoded address string |
| `location.lat` | Float | GPS latitude coordinate |
| `location.lng` | Float | GPS longitude coordinate |
| `location.pincode` | String | Postal pincode (6-digit Indian format) |
| `assignedTo` | String (nullable) | Rescue team member UID |
| `assignedName` | String (nullable) | Rescue team member name |
| `acceptedAt` | Timestamp | When ticket was accepted |
| `enRouteAt` | Timestamp | When team marked en route |
| `reachedAt` | Timestamp | When team reached location |
| `completedAt` | Timestamp | When rescue was completed |
| `createdAt` | Timestamp | Server-generated creation time |
| `updatedAt` | Timestamp | Last modification time |

**Collection: `notifications`**

| Field | Type | Description |
|-------|------|-------------|
| `id` | String | Auto-generated document ID |
| `title` | String | Notification subject (max 80 chars) |
| `message` | String | Notification body (max 500 chars) |
| `type` | String | Enum: general, status_update, alert |
| `sentBy` | String | Sender's Firebase Auth UID |
| `sentByName` | String | Sender's display name |
| `sentByRole` | String | Enum: admin, rescue |
| `targetRole` | String | Enum: citizen, rescue, all |
| `createdAt` | Timestamp | Server-generated creation time |
| `deletedBy` | Array\<String\> | UIDs of users who soft-deleted this notification |

**Collection: `admins`**

| Field | Type | Description |
|-------|------|-------------|
| `uid` | String | Admin user's Firebase Auth UID |
| `createdAt` | Timestamp | Marker document creation time |

This collection serves as a lightweight marker used by Firestore Security Rules for the `isAdmin()` check, avoiding circular `get()` calls on the users collection.

### 3.1.4 Firestore Security Rules Architecture

The security model implements defense-in-depth through declarative Firestore Security Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isSignedIn() { return request.auth != null; }
    function isAdmin() {
      return isSignedIn() &&
        exists(/databases/$(database)/documents/admins/$(request.auth.uid));
    }

    match /emergency_tickets/{ticketId} {
      allow read, list: if isSignedIn();
      allow create: if isSignedIn() && request.resource.data.userId == request.auth.uid;
      allow update: if isAdmin()
        || (isSignedIn() && resource.data.userId == request.auth.uid)
        || (isSignedIn() && request.resource.data.assignedTo == request.auth.uid);
      allow delete: if isAdmin();
    }
  }
}
```

This ensures citizens can only create tickets linked to their own UID, rescue teams can only update tickets assigned to them, and only admins can delete tickets or modify arbitrary documents.

---
\pagebreak

## 3.2 UML Diagrams

### 3.2.1 Use Case Diagram

The Use Case Diagram defines interactions between three primary actors—Citizen, Rescue Team, and Admin—and the system.

**Citizen Use Cases:**
- Register/Login to Citizen Portal
- Grant GPS Location Permission
- Create Emergency Distress Ticket (with map pinpointing)
- View Real-time Ticket Status Updates
- Receive Broadcast Notifications
- View Emergency Helpline Numbers

**Rescue Team Use Cases:**
- Register for Rescue Account (pending approval)
- Login to Rescue Dashboard
- View Nearby Pending Tickets (distance-sorted)
- Accept Pending Tickets
- Advance Ticket Status (Accepted → En Route → Reached → Completed)
- Navigate to Ticket Location (Google Maps integration)
- Send Notifications to Citizens
- View Active Tasks and Completed Missions

**Admin Use Cases:**
- Login to Admin Command Center
- View Signal Heatmap (Leaflet map with all tickets)
- View Distress Database Table (all tickets with filtering)
- Approve/Reject Pending Rescue Team Registrations
- Track Individual Ticket Locations on Map
- Broadcast Notifications to Citizens, Rescue Teams, or All Users
- Manage User Accounts
- Override AI-assigned Ticket Priority

### 3.2.2 Class Diagram

The Class Diagram establishes strict TypeScript interface typings:

**Class: Ticket**
- `id: string`
- `userId: string`
- `userName: string`
- `userPhone: string`
- `location: {lat: number, lng: number, address: string}`
- `emergencyType: EmergencyType`
- `numberOfPeople: number`
- `notes?: string`
- `mediaUrls?: string[]`
- `status: TicketStatus`
- `priority: Priority`
- `aiReasoning?: string`
- `createdAt: string`
- `assignedTeamId?: string`

**Class: User**
- `id: string`
- `name: string`
- `email: string`
- `phone: string`
- `role: UserRole`
- `isVerified: boolean`

**Class: RescueTeam**
- `id: string`
- `name: string`
- `location: {lat: number, lng: number}`
- `status: 'Available' | 'On Mission' | 'Offline'`
- `members: string[]`

**Enumerations:**
- `UserRole: 'citizen' | 'rescue' | 'admin'`
- `EmergencyType: 'Trapped' | 'Injured' | 'Medical emergency' | 'Food/Water shortage' | 'Elderly/Child rescue' | 'Other'`
- `TicketStatus: 'Pending' | 'Accepted' | 'In Progress' | 'Rescued' | 'Closed'`
- `Priority: 'Critical' | 'High' | 'Medium' | 'Low'`

### 3.2.3 Sequence Diagram

The Sequence Diagram traces the complete ticket lifecycle:

1. **Citizen** → Opens browser → Navigates to `/citizen` → AuthGuard verifies Firebase Auth token
2. **Citizen** → Clicks SOS → CreateTicketDialog opens → Map renders via React-Leaflet
3. **Citizen** → Clicks "Detect My GPS" → HTML5 Geolocation API returns (lat, lng)
4. **System** → Nominatim API reverse geocodes → Returns address + pincode
5. **Citizen** → Fills emergency type, people count, notes → Clicks "BROADCAST SOS SIGNAL"
6. **System** → Zod validates form data → `addDoc()` writes to Firestore `emergency_tickets`
7. **Firestore** → `onSnapshot` listener fires → Rescue Dashboard receives new ticket
8. **Rescue Team** → Views ticket in "Near Me" tab (sorted by Haversine distance)
9. **Rescue Team** → Clicks "Accept Signal" → `updateDoc()` sets `status: 'accepted'`, `assignedTo: uid`
10. **Firestore** → Propagates update → Citizen dashboard shows "Accepted — Rescue team en route"
11. **Rescue Team** → Advances through En Route → Reached → Completed
12. **System** → Each status change writes timestamp and propagates globally via `onSnapshot`

### 3.2.4 Activity Diagram

The Activity Diagram shows the parallel workflows:

**Citizen Flow:** Start → Open Browser → Login/Register → Dashboard → Click SOS → Grant GPS → Fill Form → Submit → View Status Updates → End

**AI Triage Flow:** Ticket Created → Genkit Flow Triggered → Gemini Evaluates (emergencyType + numberOfPeople + notes) → Zod Schema Validates Output → Priority Assigned → Reasoning Written → Ticket Updated

**Rescue Flow:** Start → Login → Dashboard → View Near Me Tab → Select Ticket → Accept → Navigate (Google Maps) → Mark En Route → Arrive → Mark Reached → Complete Rescue → Mark Completed → End

**Admin Flow:** Start → Login → Command Center → View Heatmap → Review Tickets → Approve Rescue Teams → Broadcast Notifications → Monitor Operations → End

### 3.2.5 State Chart Diagram

The ticket lifecycle state machine:

```
[Created] → (AI Triage) → [Pending]
[Pending] → (Rescue Accepts) → [Accepted]
[Accepted] → (Team Departs) → [En Route]
[En Route] → (Team Arrives) → [Reached]
[Reached] → (Rescue Complete) → [Completed]
```

Each transition writes a timestamp (`acceptedAt`, `enRouteAt`, `reachedAt`, `completedAt`) and triggers global `onSnapshot` propagation.

### 3.2.6 Object Diagram

Runtime snapshot example:
- `citizen_user_001` (User) → role: 'citizen', status: 'active'
- `ticket_abc123` (Ticket) → emergencyType: 'Trapped', priority: 'Critical', status: 'en_route', assignedTo: 'rescue_user_042'
- `rescue_user_042` (User) → role: 'rescue', status: 'approved', teamName: 'Alpha Boat 1'
- `notif_xyz789` (Notification) → title: 'Evacuation Alert', targetRole: 'all', sentByRole: 'admin'

### 3.2.7 ER Diagram (NoSQL Collections)

The entity relationships in the Firestore document model:

- **users** (1) ←→ (many) **emergency_tickets** via `userId` field
- **users** (1) ←→ (many) **emergency_tickets** via `assignedTo` field (rescue assignment)
- **users** (1) ←→ (many) **notifications** via `sentBy` field
- **admins** (1) ←→ (1) **users** via shared `uid` (marker collection for security rules)
- **notifications** → soft-delete relationship via `deletedBy[]` array containing user UIDs

---
\pagebreak

## 3.3 Module Design

### 3.3.1 Module Decomposition

FloodGuard Connect is decomposed into seven functional modules:

**Module 1: Authentication & Authorization Module**
- **Files:** `src/lib/auth.ts`, `src/firebase/provider.tsx`, `src/components/shared/AuthGuard.tsx`
- **Responsibility:** User registration (citizen/rescue), login, logout, session management, role verification, rescue team approval workflow
- **Key Functions:** `signInWithEmail()`, `signUpCitizen()`, `signUpRescue()`, `ensureAdminDocument()`, `firebaseSignOut()`, `getUserData()`
- **Design Pattern:** Context Provider (React Context API) wrapping the entire application with `FirebaseProvider` → `useFirebase()`, `useUser()`, `useAuth()` hooks

**Module 2: Distress Ticket Management Module**
- **Files:** `src/components/tickets/CreateTicketDialog.tsx`, `src/app/citizen/page.tsx`
- **Responsibility:** Ticket creation with GPS capture, reverse geocoding, form validation, Firestore document creation, real-time ticket status tracking
- **Key Functions:** `reverseGeocode()`, `handleAutoLocate()`, `handleLocationPicked()`, `onSubmit()`
- **Design Pattern:** Controlled Form with Zod schema validation via `react-hook-form` + `zodResolver`

**Module 3: AI Triage Engine Module**
- **Files:** `src/ai/flows/assess-ticket-priority.ts`, `src/ai/genkit.ts`
- **Responsibility:** Automated severity classification of distress tickets using Gemini LLM
- **Key Functions:** `assessTicketPriority()`, `assessTicketPriorityFlow()`
- **Design Pattern:** Genkit Flow with strict Zod input/output schema enforcement, Handlebars template prompting

**Module 4: Geospatial Visualization Module**
- **Files:** All page components using React-Leaflet, `src/lib/geo.ts`
- **Responsibility:** Interactive map rendering, marker management, distance calculation, proximity scoring
- **Key Functions:** `haversineDistance()`, `getProximityScore()`, dynamic Leaflet imports
- **Design Pattern:** Dynamic SSR-safe imports via `next/dynamic`, client-side-only rendering

**Module 5: Rescue Coordination Module**
- **Files:** `src/app/rescue/page.tsx`
- **Responsibility:** Ticket acceptance, multi-step status workflow, distance-sorted ticket display, Google Maps navigation integration, task management
- **Key Functions:** `handleAdvanceStatus()`, `handleStartNavigation()`, `nearbyTickets` memo computation
- **Design Pattern:** Optimistic UI with Firestore transaction updates, `useMemo` for derived state

**Module 6: Admin Command Center Module**
- **Files:** `src/app/admin/page.tsx`, `src/app/admin/users/`
- **Responsibility:** Global ticket oversight, signal heatmap, rescue team approval/rejection, user management, broadcast notifications
- **Key Functions:** `handleApproveRescuer()`, `handleResetView()`, `handleTrack()`, `loadPendingRescuers()`
- **Design Pattern:** Admin dashboard with Leaflet MapController ref pattern for programmatic map control

**Module 7: Notification Broadcasting Module**
- **Files:** `src/lib/notifications.ts`, `src/components/shared/SendNotificationDialog.tsx`, `src/components/shared/NotificationBell.tsx`
- **Responsibility:** Real-time notification delivery, role-targeted broadcasting, per-user soft-delete, notification subscription management
- **Key Functions:** `sendNotification()`, `subscribeToNotifications()`, `deleteNotificationForUser()`, `clearAllNotificationsForUser()`
- **Design Pattern:** Pub/Sub via Firestore `onSnapshot` with role-based query filtering and `arrayUnion` soft-delete

### 3.3.2 Module Interaction Flow

The modules interact through the following data flow:

1. **Citizen** interacts with Module 2 (Ticket Management) → Creates ticket in Firestore
2. Module 3 (AI Triage) evaluates the ticket → Writes priority + reasoning back to Firestore
3. Module 4 (Geospatial) renders the ticket as a map marker across all dashboards
4. **Rescue Team** interacts with Module 5 (Rescue Coordination) → Module 4 calculates Haversine distance → Tickets sorted by proximity
5. Module 5 updates ticket status → Firestore propagates via `onSnapshot` → Module 2 reflects status on Citizen dashboard
6. **Admin** interacts with Module 6 (Command Center) → Views global state via Module 4 (map) + Module 2 (ticket database)
7. Module 7 (Notifications) operates independently, allowing Module 5 and Module 6 to broadcast alerts to targeted user groups

All inter-module communication occurs through Firestore as the central event bus, ensuring loose coupling and real-time synchronization without direct module dependencies.

---
\pagebreak
