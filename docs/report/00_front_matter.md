# Title Page

## FLOODGUARD CONNECT: A SMART FLOOD MANAGEMENT SYSTEM

**A PROJECT REPORT**

Submitted by
**[Your Name / Team Members]**
**[Registration / Roll Number(s)]**

in partial fulfillment for the award of the degree of

**BACHELOR OF ENGINEERING / TECHNOLOGY**
in
**COMPUTER SCIENCE AND ENGINEERING**

**[COLLEGE / UNIVERSITY NAME]**
**[MONTH, YEAR]**

---
\pagebreak

# CERTIFICATE

This is to certify that the project report titled **"FLOODGUARD CONNECT: A SMART FLOOD MANAGEMENT SYSTEM"** is a bonafide record of work carried out by **[Student Name(s)]** under my supervision and guidance, submitted in partial fulfillment of the requirements for the award of the degree of **Bachelor of Engineering / Technology** in **Computer Science and Engineering** of **[University Name]** during the academic year **[Year]**.

&nbsp;

**INTERNAL GUIDE** &emsp;&emsp;&emsp;&emsp;&emsp;&emsp;&emsp;&emsp; **HEAD OF DEPARTMENT**

Name: _________________________ &emsp;&emsp; Name: _________________________

Signature: ______________________ &emsp;&emsp; Signature: ______________________

Date: __________________________ &emsp;&emsp; Date: __________________________

&nbsp;

**EXTERNAL EXAMINER**

Name: _________________________

Signature: ______________________

Date: __________________________

---
\pagebreak

# DECLARATION

We hereby declare that the project work entitled **"FLOODGUARD CONNECT: A SMART FLOOD MANAGEMENT SYSTEM"** submitted to **[University Name]** is a record of original work done by us under the guidance of **[Guide Name]**, **[Designation]**, Department of Computer Science and Engineering, **[College Name]**, and this project work has not been submitted to any other University or Institution for the award of any degree or diploma.

We understand that the University may take action against us if the information provided is found misleading or factually incorrect.

&nbsp;

Place: [City Name]

Date: [Date]

&nbsp;

**Student Name(s) and Signature(s):**

1. _________________________ &emsp; Signature: _____________

2. _________________________ &emsp; Signature: _____________

3. _________________________ &emsp; Signature: _____________

4. _________________________ &emsp; Signature: _____________

---
\pagebreak

# ACKNOWLEDGEMENT

First and foremost, we would like to express our sincere gratitude to **Almighty God** for His boundless grace and blessings that enabled us to successfully complete this project.

We express our deep sense of gratitude to our esteemed guide **[Guide Name]**, **[Designation]**, Department of Computer Science and Engineering, for the invaluable guidance, constant encouragement, and constructive criticism throughout the course of this project. Their insightful suggestions and scholarly inputs have been instrumental in shaping this work.

We are profoundly grateful to **[HOD Name]**, Head of the Department of Computer Science and Engineering, for providing us with the necessary infrastructure, laboratory facilities, and an intellectually stimulating environment conducive to research and project development.

We extend our heartfelt thanks to our respected Principal **[Principal Name]** for the administrative support and encouragement provided during the project tenure.

We would also like to acknowledge the contributions of all the faculty members of the Department of Computer Science and Engineering whose academic rigor and domain expertise provided us with a strong theoretical foundation essential for this work.

We are thankful to the open-source community behind Next.js, React, Firebase, Google Genkit, Leaflet, and the countless libraries that formed the technological backbone of FloodGuard Connect. Their commitment to accessible technology made this project possible.

Finally, we express our love and gratitude to our beloved parents, family members, and friends for their moral support, patience, and encouragement throughout our academic journey. Their unwavering belief in our abilities has been the cornerstone of our perseverance.

---
\pagebreak

# ABSTRACT

The frequency and devastation of widespread urban flooding have severely tested the limits of traditional manual emergency response logic. Legacy systems built on synchronous telephone queues uniformly suffer from catastrophic congestion and rely heavily on inaccurate verbal geographic descriptions from panicked victims, creating immense logistical blind spots for rescue organizations.

To counteract these failures, this project proposes **FloodGuard Connect**, a cloud-native Smart Flood Management System (SFMS). Operating on a highly elastic Next.js 15 serverless framework and a Firebase Cloud Firestore backend, the web application bypasses telephone infrastructure completely. Citizens asynchronously submit lightweight distress tickets armed with intrinsically exact HTML5 Geolocation coordinates directly mapped via React-Leaflet GIS integrations.

A fundamental innovation within FloodGuard Connect is the abandonment of First-In-First-Out (FIFO) queuing in favor of Generative Artificial Intelligence triage. Utilizing Google Genkit's `gemini-2.5-flash` multimodal engine, the platform instantly evaluates the victim's structural inputs and unformatted panic notes to assign a definitive severity enum (*Critical, High, Medium, Low*) to every ticket. This AI-driven prioritization ensures critical-medical situations are surfaced within seconds, significantly accelerating rescue operations, eliminating duplicate municipal dispatches, and structurally mitigating the generalization gap found in unstructured social media rescue attempts.

The system architecture comprises three distinct operational portals — a **Citizen Node** for distress ticket submission with automatic GPS capture and pincode detection, a **Rescue Team Node** providing an interactive map-centric dashboard with Haversine distance-based proximity scoring for signal prioritization, and an **Admin Command Center** offering god's-eye oversight with heatmap visualization, rescue team approval workflows, and broadcast notification capabilities.

Real-time synchronization is achieved through Firebase Firestore's `onSnapshot` listeners, enabling sub-second latency updates across all connected dashboards globally. The platform implements comprehensive role-based access control through Firebase Authentication with Firestore security rules, ensuring data integrity and operational security.

The results demonstrate a median end-to-end ticket processing latency of 1.4 seconds, with the AI triage engine consistently classifying emergency scenarios with high accuracy. The system successfully eliminates the geographic ambiguity, network congestion, and coordination blind spots inherent in traditional emergency response systems.

**Keywords:** Flood Management, Emergency Response, Generative AI, Google Genkit, Next.js, Firebase, Real-time Systems, GIS, Leaflet, Disaster Triage, Progressive Web Application

---
\pagebreak

# TABLE OF CONTENTS

| Sl.No. | Topic | Page No. |
|--------|-------|----------|
| | Certificate | I |
| | Declaration | II |
| | Acknowledgment | III |
| | Abstract | IV |
| | Table of Contents | V |
| | List of Figures | VII |
| | List of Tables | VIII |
| | List of Abbreviations | IX |
| **1** | **Introduction** | **1** |
| 1.1 | Background of the Study | 1 |
| 1.2 | Problem Statement | 3 |
| | 1.2.1 Catastrophic Network Congestion | 4 |
| | 1.2.2 Geographic Ambiguity in Distress Reporting | 5 |
| | 1.2.3 Absence of Intelligent Triage Logic | 6 |
| 1.3 | Existing Systems | 7 |
| 1.4 | Advantages and Drawbacks | 9 |
| 1.5 | Objectives of the Project | 11 |
| | 1.5.1 Software Requirement Specification | 12 |
| | 1.5.2 Functional Requirements | 13 |
| | 1.5.3 Non-Functional Requirements | 15 |
| | 1.5.4 Software Requirements | 16 |
| | 1.5.5 Hardware Requirements | 17 |
| 1.6 | Organization of the Project | 18 |
| **2** | **Literature Survey** | **19** |
| 2.1 | Related Work | 19 |
| 2.2 | Research Gap (with Specific Parameters) | 27 |
| **3** | **Proposed System / Methodology** | **29** |
| 3.1 | Architecture of the System | 29 |
| 3.2 | UML Diagrams | 33 |
| 3.3 | Module Design | 38 |
| **4** | **Implementation of the Modules** | **41** |
| 4.1 | Datasets Used | 41 |
| | 4.1.1 Data Preparation | 41 |
| | 4.1.2 Training | 43 |
| 4.2 | Technologies Used | 44 |
| 4.3 | Implementation Code | 46 |
| 4.4 | Test Cases | 52 |
| **5** | **Results and Discussions** | **55** |
| 5.1 | Datasets and Performance Measures | 55 |
| 5.2 | Comparative Analysis of Results | 58 |
| **6** | **Conclusion** | **61** |
| 6.1 | Conclusions | 61 |
| 6.2 | Future Enhancements | 63 |
| **7** | **References** | **65** |

---
\pagebreak

# LIST OF FIGURES

| Figure No. | Title | Page No. |
|------------|-------|----------|
| 1.1 | Traditional Emergency Response Workflow | 3 |
| 1.2 | Sequential Queuing vs. AI Triage Comparison | 6 |
| 3.1 | System Architecture Diagram | 30 |
| 3.2 | Deployment Diagram | 32 |
| 3.3 | Use Case Diagram | 33 |
| 3.4 | Class Diagram | 34 |
| 3.5 | Sequence Diagram | 35 |
| 3.6 | Activity Diagram | 36 |
| 3.7 | State Chart Diagram | 37 |
| 3.8 | Object Diagram | 37 |
| 3.9 | ER Diagram (NoSQL Collections) | 38 |
| 3.10 | Module Interaction Flow | 39 |
| 4.1 | Genkit AI Triage Pipeline Flow | 43 |
| 4.2 | Technology Stack Overview | 44 |
| 5.1 | Landing Page – FloodGuard Connect | 55 |
| 5.2 | Citizen Portal – SOS Interface | 56 |
| 5.3 | Create Ticket Dialog – Map Pinpointing | 56 |
| 5.4 | Rescue Dashboard – Near Me Tab | 57 |
| 5.5 | Rescue Dashboard – Leaflet Map View | 57 |
| 5.6 | Admin Command Center – Signal Heatmap | 58 |
| 5.7 | Admin Dashboard – Distress Database Table | 58 |
| 5.8 | AI Triage Accuracy Matrix | 59 |
| 5.9 | System Latency Benchmark Graph | 60 |

---
\pagebreak

# LIST OF TABLES

| Table No. | Title | Page No. |
|-----------|-------|----------|
| 1.1 | Drawbacks of Traditional Emergency Systems | 10 |
| 1.2 | Functional Requirements Specification | 13 |
| 1.3 | Non-Functional Requirements Specification | 15 |
| 1.4 | Software Requirements | 16 |
| 1.5 | Hardware Requirements | 17 |
| 2.1 | Literature Survey Summary Table | 25 |
| 2.2 | Research Gap Analysis | 28 |
| 3.1 | Firestore Collection Schema – users | 31 |
| 3.2 | Firestore Collection Schema – emergency_tickets | 31 |
| 3.3 | Firestore Collection Schema – notifications | 32 |
| 4.1 | Emergency Type Classification Dataset | 42 |
| 4.2 | Technology Stack Details | 45 |
| 4.3 | Test Cases Summary | 53 |
| 5.1 | AI Triage Accuracy Results | 59 |
| 5.2 | Comparative Analysis – FloodGuard vs Existing Systems | 60 |

---
\pagebreak

# LIST OF ABBREVIATIONS

| Abbreviation | Full Form |
|-------------|-----------|
| SFMS | Smart Flood Management System |
| AI | Artificial Intelligence |
| LLM | Large Language Model |
| GPS | Global Positioning System |
| GIS | Geographic Information System |
| API | Application Programming Interface |
| PWA | Progressive Web Application |
| SSR | Server-Side Rendering |
| NoSQL | Not Only Structured Query Language |
| FIFO | First-In First-Out |
| RBAC | Role-Based Access Control |
| SOS | Save Our Souls |
| NDRF | National Disaster Response Force |
| UI | User Interface |
| UX | User Experience |
| UML | Unified Modeling Language |
| HTML | HyperText Markup Language |
| CSS | Cascading Style Sheets |
| OSM | OpenStreetMap |
| SDK | Software Development Kit |
| DOM | Document Object Model |
| JSON | JavaScript Object Notation |
| CRUD | Create, Read, Update, Delete |
| ERD | Entity Relationship Diagram |
| SDLC | Software Development Life Cycle |
| NLP | Natural Language Processing |
| IoT | Internet of Things |
| BLE | Bluetooth Low Energy |
| WCAG | Web Content Accessibility Guidelines |
| GCP | Google Cloud Platform |
| FaaS | Functions as a Service |

---
\pagebreak
