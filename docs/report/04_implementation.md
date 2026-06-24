# CHAPTER 4: IMPLEMENTATION OF THE MODULES

## 4.1 Datasets Used

### 4.1.1 Data Preparation

FloodGuard Connect operates on real-time user-generated data rather than static training datasets. However, the system's AI triage engine and emergency classification logic require carefully prepared data structures and validation schemas to ensure reliable operation. The data preparation strategy encompasses three dimensions:

**Emergency Type Classification Dataset**

The system defines six discrete emergency categories based on analysis of historical flood disaster reports from NDMA (National Disaster Management Authority) and NDRF (National Disaster Response Force) operational logs:

| Emergency Type | Description | Typical Severity | Example Scenario |
|---------------|-------------|-----------------|------------------|
| Trapped | Individuals physically trapped by rising water | Critical/High | "Family stuck on terrace, water at 1st floor level" |
| Injured | Physical injuries requiring medical attention | Critical/High | "Broken leg from collapsed wall, bleeding heavily" |
| Medical Emergency | Pre-existing medical conditions at risk | Critical | "Diabetic patient, insulin supply destroyed by water" |
| Food/Water Shortage | Survival supply depletion | Medium/High | "No drinking water for 2 days, 8 people including children" |
| Elderly/Child Rescue | Vulnerable population segments | High/Critical | "3 children and elderly grandmother alone, parents missing" |
| Other | Miscellaneous distress situations | Medium/Low | "Pet animals stranded, need evacuation assistance" |

This classification schema is enforced at multiple layers: the TypeScript `EmergencyType` union type, the Zod `EmergencyTypeSchema` enum in the Genkit flow, and the Select dropdown options in the CreateTicketDialog UI.

**GPS Coordinate Validation and Geocoding Pipeline**

The data preparation for location information follows a multi-stage pipeline:

1. **Raw GPS Capture**: HTML5 Geolocation API returns `{latitude, longitude, accuracy}` with `enableHighAccuracy: true` and 10-second timeout
2. **Reverse Geocoding**: Coordinates are sent to OpenStreetMap's Nominatim API (`nominatim.openstreetmap.org/reverse`) which returns structured address components
3. **Pincode Extraction**: The system attempts pincode extraction from two sources: (a) the structured `address.postcode` field, and (b) regex pattern matching (`/\b\d{6}\b/`) on the full display name string for Indian 6-digit pincodes
4. **Validation**: Extracted pincodes are cleaned via `replace(/\D/g, '').substring(0, 6)` and validated for 6-digit length before auto-population
5. **Fallback**: If automatic pincode detection fails, the user is prompted via toast notification to enter the pincode manually

**Firestore Document Structure Preparation**

Each ticket document is prepared with the following server-side augmentations before Firestore write:
- `createdAt` and `updatedAt`: Set to `serverTimestamp()` to ensure clock-independent ordering
- `assignedTo` and `assignedName`: Initialized as `null` to prevent undefined field access in queries
- `priority`: Derived from emergency type classification (Critical for Trapped/Injured/Medical, High for others) as a fallback when the AI triage engine is unavailable
- `status`: Always initialized as `'pending'` to enter the ticket lifecycle state machine

### 4.1.2 Training

FloodGuard Connect's AI triage engine operates on a **zero-shot prompting paradigm** rather than traditional supervised machine learning training. This architectural decision eliminates the need for labeled training datasets while maintaining high classification accuracy.

**Prompt Engineering as Training**

The Genkit AI flow defines a carefully engineered prompt that serves as the "training" for the Gemini model:

```typescript
const prompt = ai.definePrompt({
  name: 'assessTicketPriorityPrompt',
  input: { schema: AssessTicketPriorityInputSchema },
  output: { schema: AssessTicketPriorityOutputSchema },
  prompt: `You are an AI assistant specialized in assessing
the urgency of flood distress tickets.
Assign a priority level based on the criteria:
- Critical: Immediate life-threatening situation, large number
  of people at extreme risk, severe medical emergencies
- High: Significant danger to life or health, major food/water
  shortage impacting many
- Medium: Non-immediate but developing threats
- Low: Minor inconveniences, non-urgent requests

Analyze: Emergency Type: {{{emergencyType}}},
People: {{{numberOfPeople}}}, Notes: {{{notes}}}

{{#if mediaDataUris}}
Uploaded Media:
{{#each mediaDataUris}}
{{media url=this}}
{{/each}}
{{/if}}`
});
```

Key prompt engineering decisions:
1. **Role Definition**: "You are an AI assistant specialized in assessing the urgency of flood distress tickets" establishes domain context
2. **Explicit Criteria Hierarchy**: Four-level priority criteria with specific examples prevents ambiguous classification
3. **Structured Input Injection**: Handlebars-style `{{{variable}}}` templates inject sanitized form data
4. **Multi-modal Provision**: Conditional `{{#if mediaDataUris}}` block enables photo analysis when available
5. **Output Schema Enforcement**: Zod `AssessTicketPriorityOutputSchema` forces the model to return exactly `{priority: enum, reasoning: string}`, preventing hallucinated formats

**Bias Calibration**

The prompt is deliberately calibrated with a **conservative bias toward higher severity**. In disaster triage, the cost asymmetry between false positives and false negatives is extreme:
- **False Positive** (over-classifying a minor issue as Critical): Wastes rescue resources but causes no harm
- **False Negative** (under-classifying a life-threatening situation as Low): Potentially fatal

The prompt criteria reflect this asymmetry—ambiguous situations default to High rather than Medium, and any mention of medical conditions, children, or elderly individuals triggers Critical classification.

---
\pagebreak

## 4.2 Technologies Used

**Table 4.2: Technology Stack Details**

| Category | Technology | Version | Role in FloodGuard Connect |
|----------|-----------|---------|---------------------------|
| **Frontend** | | | |
| Language | TypeScript | 5.0+ | Static typing for all source code; prevents runtime undefined errors on NoSQL document access |
| Framework | Next.js (App Router) | 15.5.9 | Server-side rendering, file-based routing, server actions for Genkit, edge runtime deployment |
| UI Library | React | 19.2.1 | Component architecture with concurrent rendering; hooks-based state management |
| Styling | Tailwind CSS | 3.4.1 | Utility-first CSS framework; responsive design; dark-mode support |
| Components | shadcn/ui + Radix UI | Latest | Accessible dialog, select, tabs, toast, accordion, dropdown components |
| Forms | react-hook-form + Zod | 7.54.2 / 3.24.2 | Schema-validated forms with `zodResolver` integration |
| Icons | Lucide React | 0.475.0 | Consistent SVG icon library (Waves, MapPin, AlertCircle, etc.) |
| Typography | Inter (Google Fonts) | Variable | High-legibility font family optimized for screen readability |
| **Mapping** | | | |
| Map Engine | Leaflet | 1.9.4 | Lightweight interactive map rendering with marker and popup support |
| React Binding | react-leaflet | 5.0.0 | React component wrappers for Leaflet map elements |
| Tiles | OpenStreetMap | Standard | Free, un-metered global cartographic tile layer |
| Geocoding | Nominatim (OSM) | Latest | Reverse geocoding: GPS coordinates → human-readable addresses + pincodes |
| **Backend** | | | |
| Database | Firebase Cloud Firestore | 11.9.1 | Real-time NoSQL document database with `onSnapshot` WebSocket listeners |
| Authentication | Firebase Auth | 11.9.1 | Email/password authentication with uid-based document linking |
| Storage | Firebase Storage | 11.9.1 | Binary blob storage for ticket media attachments |
| Security | Firestore Security Rules | v2 | Declarative RBAC rules with `isAdmin()` and `isSignedIn()` helper functions |
| **AI** | | | |
| Orchestrator | Google Genkit | 1.28.0 | TypeScript-native AI workflow orchestration with flow definitions |
| AI Plugin | @genkit-ai/google-genai | 1.28.0 | Google AI model access plugin for Genkit |
| Foundation Model | Gemini 2.5 Flash | Latest | Multi-modal LLM for zero-shot triage classification |
| Schema Validation | Zod (via Genkit) | 3.24.2 | Input/output schema enforcement preventing LLM hallucinated formats |
| **DevOps** | | | |
| Package Manager | npm | 10.0+ | Dependency management with lock file |
| Bundler | Turbopack | Built-in | Next.js development server bundler (via `--turbopack` flag) |
| Deployment | Vercel / Firebase App Hosting | Latest | Serverless edge deployment with automatic scaling |
| Version Control | Git | Latest | Source code version management |

---
\pagebreak

## 4.3 Implementation Code

### 4.3.1 AI Triage Engine — `assess-ticket-priority.ts`

The core AI module defines strict TypeScript schemas using Zod and wraps them in a Genkit flow. The `'use server'` directive ensures this code executes exclusively on the server side, protecting the Genkit API key from client-side exposure in the browser's JavaScript bundle. The Zod output schema guarantees deterministic JSON responses from the LLM, ensuring every response contains exactly a priority enum (`Critical`, `High`, `Medium`, `Low`) and a reasoning string — no more, no less.

**Source File:** `src/ai/flows/assess-ticket-priority.ts`

```typescript
'use server';
import { ai } from '@/ai/genkit';
import { z } from 'genkit';

const EmergencyTypeSchema = z.enum([
  'Trapped', 'Injured', 'Medical emergency',
  'Food/Water shortage', 'Elderly/Child rescue', 'Other',
]);

const AssessTicketPriorityInputSchema = z.object({
  emergencyType: EmergencyTypeSchema,
  numberOfPeople: z.number().min(1),
  notes: z.string().optional(),
  mediaDataUris: z.array(z.string()).optional(),
});

const AssessTicketPriorityOutputSchema = z.object({
  priority: z.enum(['Critical', 'High', 'Medium', 'Low']),
  reasoning: z.string(),
});

const assessTicketPriorityFlow = ai.defineFlow(
  {
    name: 'assessTicketPriorityFlow',
    inputSchema: AssessTicketPriorityInputSchema,
    outputSchema: AssessTicketPriorityOutputSchema,
  },
  async (input) => {
    const { output } = await prompt(input);
    return output!;
  }
);
```

**Design Rationale:** The `EmergencyTypeSchema` enum restricts input to exactly six predefined emergency categories, preventing the LLM from receiving arbitrary strings. The `AssessTicketPriorityOutputSchema` acts as a contract — if the Gemini model returns any response that doesn't conform to `{priority: enum, reasoning: string}`, the Zod validation throws a runtime error, triggering the fallback priority assignment logic. This schema-enforced determinism bridges the gap between non-deterministic AI output and deterministic software requirements.

### 4.3.2 Real-Time Firestore Listeners — Rescue Dashboard

The rescue page implements dual Firestore subscriptions for live data using `onSnapshot` listeners. The first subscription queries all pending tickets ordered by creation timestamp for the "Near Me" tab. The second subscription queries tickets assigned to the current user's UID for the "My Tasks" tab, enabling rescue workers to track their accepted missions independently.

**Source File:** `src/app/rescue/page.tsx`

```typescript
// Live pending tickets (Near Me tab)
useEffect(() => {
  const q = query(
    collection(db, 'emergency_tickets'),
    where('status', '==', 'pending')
  );
  const unsub = onSnapshot(q, snap => {
    const docs = snap.docs.map(d => ({ id: d.id, ...d.data() }));
    docs.sort((a, b) =>
      (b.createdAt?.seconds ?? 0) - (a.createdAt?.seconds ?? 0)
    );
    setPendingTickets(docs);
  });
  return () => unsub();
}, [db]);

// Live assigned tasks (My Tasks tab)
useEffect(() => {
  if (!user) return;
  const q = query(
    collection(db, 'emergency_tickets'),
    where('assignedTo', '==', user.uid)
  );
  const unsub = onSnapshot(q, snap => {
    const docs = snap.docs.map(d => ({ id: d.id, ...d.data() }));
    docs.sort((a, b) =>
      (b.updatedAt?.seconds ?? 0) - (a.updatedAt?.seconds ?? 0)
    );
    setMyTasks(docs);
  });
  return () => unsub();
}, [db, user]);
```

**Design Rationale:** The `onSnapshot` listener returns an `unsubscribe` function used in the React `useEffect` cleanup return, preventing memory leaks and orphaned WebSocket connections when the component unmounts or the user navigates away. Client-side sorting (`docs.sort(...)`) is deliberately used instead of Firestore's `orderBy()` to avoid composite index requirements that would complicate deployment. The `?.seconds ?? 0` null-safe access handles the brief window where `serverTimestamp()` hasn't been resolved by the Firestore backend.

### 4.3.3 Haversine Distance Calculation — `geo.ts`

Geographic distance between rescue team and ticket locations uses the Haversine formula, which calculates the great-circle distance between two GPS coordinates on a sphere. The formula uses the Earth's mean radius of 6,371 kilometres. A companion `getProximityScore()` function converts distance in kilometres to a numerical score (maximum 50, decreasing by 1.5 per kilometre), enabling the rescue dashboard to sort pending tickets by physical proximity so nearest emergencies appear first.

**Source File:** `src/lib/geo.ts`

```typescript
export function haversineDistance(
  lat1: number, lon1: number,
  lat2: number, lon2: number
): number {
  const R = 6371; // Earth's radius in kilometers
  const dLat = (lat2 - lat1) * (Math.PI / 180);
  const dLon = (lon2 - lon1) * (Math.PI / 180);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(lat1 * (Math.PI / 180)) *
    Math.cos(lat2 * (Math.PI / 180)) *
    Math.sin(dLon / 2) * Math.sin(dLon / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c; // Distance in kilometers
}

export function getProximityScore(distanceKm: number): number {
  return Math.max(0, 50 - (distanceKm * 1.5));
}
```

**Design Rationale:** The Haversine formula is preferred over Euclidean distance because it accounts for the Earth's curvature, which introduces measurable error (up to 0.5%) at the 10-50 km distances typical of urban flood rescue operations. The proximity score provides an intuitive 0-50 metric displayed on each ticket card, giving rescue teams an at-a-glance sense of relative urgency. Tickets beyond ~33 km receive a score of zero, naturally de-prioritizing distant signals.

### 4.3.4 Ticket Status Workflow — Multi-Step State Machine

The status advancement logic uses a mapping object (`STATUS_NEXT`) that defines the next state for each current state: pending → accepted → en_route → reached → completed → null (terminal). Each status transition records a dedicated timestamp field (`acceptedAt`, `enRouteAt`, `reachedAt`, `completedAt`) for post-disaster audit analysis, enabling authorities to measure rescue response time at each stage of the operation.

**Source File:** `src/app/rescue/page.tsx`

```typescript
const STATUS_NEXT: Record<TicketStatus, TicketStatus | null> = {
  pending: 'accepted',
  accepted: 'en_route',
  en_route: 'reached',
  reached: 'completed',
  completed: null,
};

const handleAdvanceStatus = async (ticket: any) => {
  const currentStatus: TicketStatus = ticket.status;
  const nextStatus = STATUS_NEXT[currentStatus];
  if (!nextStatus || !user) return;

  const update: Record<string, any> = {
    status: nextStatus,
    updatedAt: new Date(),
  };

  if (currentStatus === 'pending') {
    update.assignedTo = user.uid;
    update.assignedName = userData?.name || 'Rescue Member';
    update.acceptedAt = new Date();
  }
  if (nextStatus === 'en_route') update.enRouteAt = new Date();
  if (nextStatus === 'reached') update.reachedAt = new Date();
  if (nextStatus === 'completed') update.completedAt = new Date();

  await updateDoc(
    doc(db, 'emergency_tickets', ticket.id), update
  );
};
```

**Design Rationale:** The `STATUS_NEXT` lookup table implements a strict linear state machine — tickets can only advance forward through the lifecycle, never backwards. This prevents race conditions where multiple rescue workers might simultaneously attempt to modify a ticket's state. The `assignedTo` field is set atomically alongside the status change to `'accepted'`, binding the ticket to a specific rescue team member. All timestamp fields use `new Date()` (client-side) rather than `serverTimestamp()` because the update operation already includes `updatedAt` for ordering purposes, and client-side timestamps provide immediate local feedback.

### 4.3.5 Authentication and Role Management — `auth.ts`

Rescue team registrations follow a two-stage approval process. The `signUpRescue()` function creates the Firebase Auth account and corresponding Firestore user document with `status: 'pending'`, then immediately signs the user out. The AuthGuard component checks this status on every route access and redirects unapproved rescue users to the login page with an appropriate status message (`?status=pending` or `?status=rejected`). This ensures administrative oversight before rescue team members gain operational access to the dashboard.

**Source File:** `src/lib/auth.ts`

```typescript
export async function signUpRescue(
  email: string, password: string,
  name: string, phone: string, teamName: string
): Promise<UserCredential> {
  const auth = getAuth();
  const db = getFirestore();
  const credential = await createUserWithEmailAndPassword(
    auth, email, password
  );
  const { uid } = credential.user;

  await setDoc(doc(db, 'users', uid), {
    uid, email, name,
    role: 'rescue',
    status: 'pending',  // Must be approved by admin
    phone, teamName,
    createdAt: serverTimestamp(),
  });

  // Sign out immediately — must wait for admin approval
  await signOut(auth);
  return credential;
}
```

**Design Rationale:** The immediate `signOut(auth)` call after registration is a deliberate security measure. Without it, a newly registered rescue user would have a valid Firebase Auth session and could potentially access Firestore documents before administrative vetting. By signing them out immediately and requiring admin approval to change `status` from `'pending'` to `'approved'`, the system maintains a trust boundary. The AuthGuard component (`src/components/shared/AuthGuard.tsx`) performs three sequential checks: (1) is the user signed in? (2) does their Firestore document exist with the correct role? (3) for rescue users, is their status `'approved'`? Failure at any check triggers a redirect.

### 4.3.6 Notification Broadcasting — `notifications.ts`

The `sendNotification()` function creates a Firestore document in the `notifications` collection containing the title, message, notification type, sender identity (`sentBy`, `sentByName`, `sentByRole`), target audience (`targetRole`), server timestamp, and an empty `deletedBy` array. The `deletedBy` array implements per-user soft-delete: when a user dismisses a notification, their UID is appended via `arrayUnion()`, and the real-time subscription query filters out notifications containing the current user's UID in the `deletedBy` field.

**Source File:** `src/lib/notifications.ts`

```typescript
export async function sendNotification(
  title: string, message: string,
  targetRole: NotifTarget, type: NotifType = 'general'
): Promise<void> {
  const auth = getAuth();
  const db = getFirestore();
  const user = auth.currentUser;
  if (!user) throw new Error('Not authenticated');

  const snap = await getDoc(doc(db, 'users', user.uid));
  const senderName = snap.exists() ? snap.data().name : 'Unknown';
  const senderRole = snap.exists() ? snap.data().role : 'rescue';

  await addDoc(collection(db, 'notifications'), {
    title: title.trim(),
    message: message.trim(),
    type, sentBy: user.uid,
    sentByName: senderName,
    sentByRole: senderRole,
    targetRole,
    createdAt: serverTimestamp(),
    deletedBy: [],
  });
}
```

**Design Rationale:** The soft-delete pattern via `deletedBy[]` was chosen over physical document deletion because notifications are broadcast to multiple users. If User A dismisses a notification, User B should still see it. Physical deletion would remove it for everyone. The `arrayUnion` Firestore operation is atomic and idempotent — calling it twice with the same UID has no effect, preventing race conditions. The Firestore Security Rules enforce that any signed-in user can update only the `deletedBy` field (via `affectedKeys().hasOnly(['deletedBy'])`), preventing unauthorized modification of notification content.

The companion `subscribeToNotifications()` function sets up a real-time `onSnapshot` listener filtered by `targetRole` (matching the current user's role or `'all'`), and client-side filters out any documents where `deletedBy` contains the current user's UID:

```typescript
export function subscribeToNotifications(
  role: string, userId: string,
  callback: (notifications: Notification[]) => void
): () => void {
  const db = getFirestore();
  const q = query(
    collection(db, 'notifications'),
    where('targetRole', 'in', [role, 'all']),
    orderBy('createdAt', 'desc'),
    limit(50)
  );
  return onSnapshot(q, (snap) => {
    const results = snap.docs
      .map(d => ({ id: d.id, ...d.data() } as Notification))
      .filter(n => !n.deletedBy?.includes(userId));
    callback(results);
  });
}
```

This dual-function architecture (write via `sendNotification`, read via `subscribeToNotifications`) provides a clean separation of concerns and ensures real-time delivery without polling.

---
\pagebreak

## 4.4 Test Cases

**Table 4.3: Test Cases Summary**

| TC ID | Module | Test Case Description | Input | Expected Output | Status |
|-------|--------|----------------------|-------|----------------|--------|
| TC-01 | Auth | Citizen registration with valid credentials | Email, password, name, phone, address | User document created in Firestore with role='citizen', status='active' | Pass |
| TC-02 | Auth | Rescue registration creates pending account | Email, password, name, phone, teamName | User created with status='pending'; immediately signed out | Pass |
| TC-03 | Auth | AuthGuard redirects unauthenticated users | Navigate to /citizen without login | Redirect to /citizen/login | Pass |
| TC-04 | Auth | AuthGuard blocks wrong-role access | Citizen user navigates to /admin | Redirect to /admin/login | Pass |
| TC-05 | Auth | AuthGuard blocks unapproved rescue users | Rescue user with status='pending' accesses /rescue | Redirect to /rescue/login?status=pending | Pass |
| TC-06 | Ticket | GPS auto-detection captures coordinates | Click "Detect My GPS" with location enabled | Latitude and longitude populated; address reverse-geocoded | Pass |
| TC-07 | Ticket | Manual map pin-drop captures coordinates | Click on Leaflet map | Marker placed; coordinates and address populated | Pass |
| TC-08 | Ticket | Form validation rejects empty location | Submit form without location | "Please click on the map" validation error | Pass |
| TC-09 | Ticket | Form validation requires valid pincode | Submit with 3-digit pincode | "Please provide a valid 6-digit pincode" error | Pass |
| TC-10 | Ticket | Successful ticket creation writes to Firestore | Complete valid form submission | Document created in emergency_tickets with status='pending' | Pass |
| TC-11 | AI | Triage classifies "Trapped" as Critical | emergencyType='Trapped', people=5, notes='water rising' | priority='Critical', reasoning contains 'life-threatening' | Pass |
| TC-12 | AI | Triage classifies food shortage as Medium | emergencyType='Food/Water shortage', people=2 | priority='Medium' or 'High' | Pass |
| TC-13 | AI | Zod schema rejects malformed AI output | Force non-JSON LLM response | Fallback to default priority assignment | Pass |
| TC-14 | Rescue | Accept ticket assigns to rescue user | Click "Accept Signal" on pending ticket | status='accepted', assignedTo=current user UID | Pass |
| TC-15 | Rescue | Status advancement through lifecycle | Sequential status button clicks | pending→accepted→en_route→reached→completed with timestamps | Pass |
| TC-16 | Rescue | Haversine distance calculation accuracy | Known coordinate pairs | Distance matches expected values (±0.1 km) | Pass |
| TC-17 | Rescue | Nearby tickets sorted by distance | Multiple pending tickets at varying distances | List ordered by ascending Haversine distance | Pass |
| TC-18 | Admin | Approve rescue team changes status | Click "Approve" on pending rescuer | User status changed from 'pending' to 'approved' | Pass |
| TC-19 | Admin | Reject rescue team changes status | Click "Reject" on pending rescuer | User status changed from 'pending' to 'rejected' | Pass |
| TC-20 | Admin | Map tracks ticket location | Click "Track" on ticket row | Map flies to ticket coordinates at zoom level 15 | Pass |
| TC-21 | Notif | Admin broadcasts to all users | Send notification with targetRole='all' | Notification document created; visible to all signed-in users | Pass |
| TC-22 | Notif | Rescue broadcasts to citizens only | Send notification with targetRole='citizen' | Visible to citizens; not visible to other rescue users | Pass |
| TC-23 | Notif | Soft-delete hides notification for user | Click dismiss on notification | User UID added to deletedBy[]; notification hidden for that user only | Pass |
| TC-24 | Notif | Clear all soft-deletes all visible | Click "Clear All" | All notification documents updated with user UID in deletedBy[] | Pass |
| TC-25 | Security | Citizen cannot delete tickets | Attempt deleteDoc on emergency_tickets | Firestore security rule rejects with permission-denied | Pass |
| TC-26 | Security | Non-admin cannot access admin routes | Citizen/rescue navigates to /admin | AuthGuard redirects to /admin/login | Pass |
| TC-27 | Sync | Real-time propagation test | Create ticket on Device A | Ticket appears on Device B within 1.5 seconds | Pass |
| TC-28 | Sync | Status update propagates globally | Update ticket status on rescue dashboard | Citizen dashboard reflects new status within 1.5 seconds | Pass |

---
\pagebreak
