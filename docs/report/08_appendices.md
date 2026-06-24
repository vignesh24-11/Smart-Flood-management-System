# APPENDIX A: FEASIBILITY STUDY

## A.1 Introduction

The feasibility study evaluates the viability, practicality, and structural integrity of the FloodGuard Connect project before considerable engineering resources are committed. Given the high-stakes nature of a disaster response application, failing structurally during a real-time event is unacceptable. The study is delineated into three core domains: Technical Feasibility, Economic Feasibility, and Operational Feasibility (frequently referred to as the TELOS framework).

## A.2 Technical Feasibility

Technical feasibility determines whether the available technology is robust enough to fulfill the proposed objectives, specifically maintaining high availability under load and parsing unstructured human panic via Artificial Intelligence.

**Infrastructure Scalability:**
Traditional servers fail during crises because user traffic spikes exponentially within minutes (the "hug of death"). By utilizing Vercel's serverless edge networks, Next.js functions are instantiated per request automatically. The system scales from 10 users to 100,000 users seamlessly without manual provisioning. Firebase Cloud Firestore, backed by Google Cloud Platform's globally distributed node mesh, provides automatic horizontal scaling for both read and write operations.

**AI Competency (Genkit + Gemini):**
Is a Large Language Model (LLM) capable of performing triage reliably? The integration of Google's Gemini 2.5 Flash model via Genkit allows the system to evaluate text deterministically. Using strict JSON schemas (via Zod), the LLM guarantees its output matches identical software structures, bridging the gap between non-deterministic AI and deterministic software requirements. The zero-shot prompting paradigm eliminates the need for domain-specific training data, making the system deployable without extensive data collection.

**Geospatial Processing:**
The HTML5 Geolocation API successfully retrieves sub-10 meter vector coordinates across 95% of tested modern smartphones. Mapping these points via React-Leaflet is computationally lightweight and highly feasible for low-end dispatch tablets. OpenStreetMap tiles are freely available without API key restrictions or usage limits.

**Browser Compatibility:**
The Progressive Web Application architecture ensures cross-browser compatibility. Next.js 15 with React 19 generates standards-compliant HTML5 that renders correctly on Chrome 90+, Safari 14+, Firefox 88+, and Edge 90+—covering over 98% of global browser market share.

**Assessment: TECHNICALLY FEASIBLE** ✓

## A.3 Economic Feasibility

Economic feasibility assesses the cost-to-benefit ratio of deploying this architecture.

**Development Costs:**
By utilizing open-source frameworks (React, Next.js, Tailwind CSS, Leaflet, Radix UI), licensing and framework costs are strictly zero. The developers construct the logic without paying software royalties. The entire technology stack is available under permissive open-source licenses (MIT, Apache 2.0).

**Operational Costs (Pay-as-you-go):**
Traditional dispatch software requires purchasing $100,000+ mainframe servers sitting idle 99% of the year. Cloud platforms like Firebase and Vercel bill exclusively for successful read/write operations and function invocations (fractions of a cent per operation). The cost structure breaks down as follows:

| Service | Non-Disaster Period | During Active Flood | Annual Estimate |
|---------|--------------------|--------------------|----------------|
| Vercel (Next.js hosting) | Free tier sufficient | ~$20-50/day | ~$200-500/year |
| Firebase Firestore | Free tier (50K reads/day) | ~$5-15/day | ~$100-300/year |
| Firebase Auth | Free (unlimited users) | Free | $0 |
| Google Genkit (Gemini API) | Minimal usage | ~$10-30/day | ~$150-400/year |
| OpenStreetMap tiles | Free | Free | $0 |
| **Total** | **~$0/month** | **~$35-95/day** | **~$450-1200/year** |

Compared to the $100,000+ annual cost of traditional dispatch infrastructure, FloodGuard Connect represents a **99% cost reduction** while providing superior functionality.

**Return on Investment:**
The primary return is measured in human lives saved and the reduction of wasted search fuel for rescue boats. Automating dispatcher triage significantly lowers the municipal payroll overhead required to command a chaotic event. Post-disaster data analytics from the comprehensive Firestore audit trail enables evidence-based urban planning that prevents future flood damage.

**Assessment: ECONOMICALLY FEASIBLE** ✓

## A.4 Operational Feasibility

Operational feasibility examines whether end-users (distressed victims, rescue teams, administrators) will successfully utilize the platform without formal training.

**Citizen Perspective:**
The core workflow demands absolutely zero onboarding. Victims navigate to a URL, press "Grant Location," select their emergency type from a dropdown, optionally type their situation, and press "BROADCAST SOS SIGNAL." The entire process completes in under 10 seconds. The absence of a cumbersome App Store download process guarantees ultimate operational accessibility when cell towers offer degraded speeds. The interface uses the universally recognized SOS visual language (red color, alert icons) that transcends literacy barriers.

**Rescue Team Perspective:**
The rescue dashboard replicates intuitive map applications that rescue teams use daily (like Google Maps). The "Near Me" tab presents tickets as cards sorted by distance—the nearest emergency is always at the top. Accepting a ticket requires a single tap. Status advancement (En Route → Reached → Completed) requires sequential single-tap button presses. The oversized touch targets (≥48px) accommodate operation with wet gloves or in heavy rain.

**Admin Perspective:**
The command center interface provides god's-eye situational awareness through familiar dashboard paradigms (statistics cards, data tables, interactive maps). Rescue team approval follows a simple two-button (Approve/Reject) workflow. Notification broadcasting uses a standard form dialog pattern familiar to any email user.

**Assessment: OPERATIONALLY FEASIBLE** ✓

---
\pagebreak

# APPENDIX B: SDLC MODEL

## B.1 Software Development Life Cycle

FloodGuard Connect follows an **Agile-Iterative SDLC model** with the following phases:

**Phase 1: Requirements Gathering and Analysis (Week 1-2)**
- Studied NDMA disaster reports and NDRF operational procedures
- Analyzed existing emergency management applications and their limitations
- Defined functional and non-functional requirements
- Created user personas for Citizen, Rescue Team, and Admin roles

**Phase 2: System Design (Week 3-4)**
- Designed three-tier cloud-native architecture
- Created Firestore NoSQL database schema
- Produced UML diagrams (Use Case, Class, Sequence, Activity, State Chart)
- Designed UI wireframes for all three portals
- Selected technology stack based on feasibility study

**Phase 3: Implementation - Sprint 1: Foundation (Week 5-7)**
- Set up Next.js 15 project with TypeScript configuration
- Integrated Firebase Authentication and Firestore
- Implemented user registration and login flows for all three roles
- Created AuthGuard role-based route protection
- Built landing page with role selection

**Phase 4: Implementation - Sprint 2: Core Features (Week 8-11)**
- Developed CreateTicketDialog with Leaflet map integration
- Implemented HTML5 Geolocation API and Nominatim reverse geocoding
- Built Genkit AI triage pipeline with Zod schema enforcement
- Created citizen dashboard with real-time ticket tracking
- Developed rescue dashboard with Near Me and Tasks tabs

**Phase 5: Implementation - Sprint 3: Advanced Features (Week 12-14)**
- Built admin command center with signal heatmap
- Implemented rescue team approval workflow
- Developed notification broadcasting system
- Added Haversine distance calculation and proximity scoring
- Integrated Google Maps navigation for rescue teams

**Phase 6: Testing and Quality Assurance (Week 15-16)**
- Executed 28 test cases across all modules
- Performed AI triage accuracy testing with 50 scenarios
- Conducted real-time synchronization latency benchmarking
- Validated Firestore security rules
- Performed cross-browser and mobile responsiveness testing

**Phase 7: Documentation and Deployment (Week 17-18)**
- Compiled comprehensive project documentation
- Prepared deployment configuration for Vercel and Firebase
- Created user guides for all three portal roles
- Finalized project report

---
\pagebreak

# APPENDIX C: GLOSSARY OF TERMS

| Term | Definition |
|------|-----------|
| **Cloud-Native** | Software designed specifically to run on cloud infrastructure, leveraging elasticity, scalability, and managed services |
| **Document-Collection Model** | NoSQL database paradigm where data is stored as JSON-like documents organized into collections, as used by Firestore |
| **Edge Network** | Geographically distributed server infrastructure that serves content from locations closest to the end user |
| **Event-Driven Architecture** | System design where components react to events (data changes) rather than polling for updates |
| **Haversine Formula** | Mathematical formula for calculating great-circle distance between two GPS coordinates on a sphere |
| **Hallucination (AI)** | When an AI model generates plausible-sounding but factually incorrect or structurally invalid output |
| **Hydration** | Process where a server-rendered HTML page becomes interactive by attaching JavaScript event handlers in the browser |
| **Large Language Model (LLM)** | AI model trained on vast text corpora capable of understanding and generating human-like text |
| **Nominatim** | OpenStreetMap's geocoding service that converts coordinates to addresses (reverse geocoding) and vice versa |
| **onSnapshot** | Firebase Firestore's real-time listener that pushes data changes to connected clients via WebSocket |
| **Progressive Web Application** | Web application that uses modern browser APIs to provide app-like experiences without app store installation |
| **Reverse Geocoding** | Converting geographic coordinates (latitude/longitude) into human-readable street addresses |
| **Schema Enforcement** | Using validation libraries (like Zod) to guarantee that data structures conform to predefined types |
| **Server Action** | Next.js feature allowing functions marked with `'use server'` to execute on the server from client components |
| **Serverless** | Cloud computing model where the provider manages server infrastructure; developers deploy code as functions |
| **Soft Delete** | Marking a record as deleted for a specific user without physically removing it from the database |
| **WebSocket** | Communication protocol providing full-duplex (bidirectional) real-time data transfer over a single TCP connection |
| **Zero-Shot Prompting** | Using an AI model to perform a task it wasn't specifically trained for, relying on general knowledge and in-context instructions |
| **Zod** | TypeScript-first schema validation library that provides runtime type checking and data transformation |

---
\pagebreak
