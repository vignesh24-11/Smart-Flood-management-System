# CHAPTER 8: SYSTEM ANALYSIS

## 8.1 Introduction to UML Modeling
System Analysis identifies the conceptual architecture dictating the operational state of the FloodGuard Connect platform. To provide a rigorous, empirical review of the backend processing logic and the user interfaces, we employ Unified Modeling Language (UML) diagrams. These diagrams offer distinct viewpoints ranging from user interactivities to the physical cloud deployment mechanisms.

*(Note: The corresponding images for these diagrams are generated and stored in the `smfm img` directory attached to this project.)*

## 8.2 Use Case Diagram
The Use Case Diagram defines the highest-level interactions between the three primary actors—Citizen, Rescue Team, and System Admin—and the Next.js application core.

![Use Case Diagram](../../smfm%20img/01_UseCase_Diagram.png)

_Figure 8.1: Use Case Diagram_  
The Citizen is localized entirely to the report generation and tracking workflows. The Rescue Team handles ticket state changes and live-navigation. The Admin retains god-level privileges overlaying both groups, including the unique capability to manually override an AI-generated priority metric if ground-truth proves it overly severe or lenient. 

## 8.3 Class Diagram and Object Modularity
The Class Diagram establishes the strict typings imposed upon the NoSQL database through TypeScript interfaces. By modelling these as classes, we verify the data constraints before performing expensive cloud writes.

![Class Diagram](../../smfm%20img/06_Class_Diagram.png)  
![Object Diagram](../../smfm%20img/08_Object_Diagram.png)

_Figure 8.2 & 8.3: Class & Object Diagram_  
A `Ticket` object is the nucleus of the system. It inherits multiple relationships connecting specifically to an `AssignedTeam` mechanism. In the Object diagram, we witness a snapshot of a runtime environment: A `citizen123` has successfully instantiated `ticket456`, which sits within the `Critical` state layer.

## 8.4 State Chart & Activity Workflows
A distress ticket transitions through a strict lifecycle. It is not sufficient to merely track coordinates; measuring the flow of operations is required to audit the speed of a municipal rescue squad.

![Activity Diagram](../../smfm%20img/05_Activity_Diagram.png)  
![State Chart Diagram](../../smfm%20img/09_StateChart_Diagram.png)

_Figure 8.4 & 8.5: Activity & State Machine Diagram_  
The state model emphasizes the AI Triage "black box". Once a ticket enters `Pending`, no human views it until it exits `AI_Evaluating`. The Genkit prompt effectively determines whether the ticket gets surfaced rapidly. Ultimately, the ticket settles into a `Closed` terminal state, ceasing DB listeners and removing it from the active map arrays.

## 8.5 Sequence Diagram (Communication Protocols)
A sequence diagram is critical to unearth the chronologies between the frontend UI, the Firebase NoSQL database, and the Genkit backend functions. 

![Sequence Diagram](../../smfm%20img/03_Sequence_Diagram.png)

_Figure 8.6: Sequence Diagram_  
Notice the asynchronous handshake. The Next.js API acts as the primary router. When the user fires a POST request, it hits the Firestore DB. FireStore immediately triggers the Vercel backend function, which bridges an RPC call to the Google Gemini Pro Model. The Model returns its `Priority`, appending it to the ticket, completing the autonomous communication loop before human Rescue Teams accept it.
