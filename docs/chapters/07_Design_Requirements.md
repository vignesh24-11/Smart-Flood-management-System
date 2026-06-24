# CHAPTER 7: DESIGN REQUIREMENTS

## 7.1 Defining System Boundaries
The design requirements document specifically defines the explicit constraints and required capabilities of the FloodGuard Connect ecosystem. A Smart Flood Management System must balance complex backend telemetry against the necessity for an extremely simple frontend UI. These requirements are broadly categorized into Functional Constraints (actions the system must complete) and Non-Functional Constraints (qualities the system must possess).

## 7.2 Functional Requirements
Functional requirements dictate the definitive actions that the Citizen, the Rescue Team, and the Admin users are authorized to perform. 

### 7.2.1 Core Telemetry & Authentication 
- **FR1 (Citizen Ticket Generation)**: The system shall provide an unauthenticated public route for citizens to create an emergency vector ticket. The system MUST solicit the browser for HTML5 Geolocation.
- **FR2 (Multimodal Upload)**: The system shall permit the user to attach image metrics to their ticket, uploading the binary blobs to Firebase Storage before committing the ticket reference to Firestore.
- **FR3 (Role-Based Access Control)**: The system shall authenticate Rescue Teams and Administrators via Firebase Auth. Only authenticated users with explicit "Team" or "Admin" roles can access the `/team` and `/admin` routes.

### 7.2.2 AI Triage & Verification 
- **FR4 (Automated AI Pipeline)**: Upon ticket creation, the system shall trigger a Genkit server function (`assessTicketPriorityFlow`). The function shall pass the emergency type, notes, and person count to the Gemini model to establish a `Critical`, `High`, `Medium`, or `Low` status alongside an explicit reasoning text.
- **FR5 (Dashboard Polling)**: The Team dashboard shall display tickets as interactive map markers. Red markers signify `Critical`, Orange `High`, Yellow `Medium`, and Green `Low`. 
- **FR6 (Status Lifecycles)**: A Rescue Team shall be able to dynamically click a ticket and change its status from `Pending` -> `Accepted` -> `Rescuing` -> `Closed`.

## 7.3 Non-Functional Requirements
Non-functional requirements describe the operational quality and hardware expectations required for deployment.

- **NFR1 (Real-Time Latency)**: When a rescue worker changes a ticket status to "Accepted", the icon MUST visually change across all globally synchronized dashboards within 1.5 seconds.
- **NFR2 (Algorithmic Determinism)**: Large Language Models are prone to hallucinating formats. Genkit must leverage a strict `z.object()` output schema, forcing the Gemini engine to return valid JSON strings. A failure to parse JSON shall fallback to "Medium" priority.
- **NFR3 (Responsive Availability)**: The Citizen interface must be responsive (Mobile-First CSS). Elements must scale to smartphone viewports flawlessly. The Admin view assumes a 1080p desktop monitor and should optimize map space accordingly.
- **NFR4 (Security Standards)**: Database operations MUST be governed by Firestore Security Rules. A citizen can only `create` an object in the `tickets` collection, but cannot `list` or `delete` items. Only an authenticated Admin can `delete` a ticket.
