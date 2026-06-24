$outDir = "C:\Users\VIGNESH\Downloads\flood-main\smfm img"
if (-Not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir }

function Generate-Mermaid {
    param($name, $diagram)
    $outFile = Join-Path $outDir "$name.png"
    Write-Host "Generating $name.png..."
    try {
        Invoke-RestMethod -Uri "https://kroki.io/mermaid/png" -Method Post -Body $diagram -ContentType "text/plain" -OutFile $outFile
        Write-Host "Successfully saved $outFile"
    } catch {
        Write-Host "Error generating $name.png: $_"
    }
}

$useCase = @"
flowchart LR
    Citizen([Citizen])
    Team([Rescue Team])
    Admin([Admin])
    
    UC1(Register/Login)
    UC2(Report Distress Ticket)
    UC3(Track Team Location)
    UC4(Receive Safety Alerts)
    
    Citizen --> UC1
    Citizen --> UC2
    Citizen --> UC3
    Citizen --> UC4
    
    UC5(Login to Dashboard)
    UC6(View Assigned Tickets)
    UC7(Update Rescue Status)
    UC8(Get Navigation Route)
    
    Team --> UC5
    Team --> UC6
    Team --> UC7
    Team --> UC8
    
    UC9(Verify Rescue Teams)
    UC10(Monitor Distress Map)
    UC11(Assign Tickets Manually)
    UC12(Override AI Priority)
    
    Admin --> UC9
    Admin --> UC10
    Admin --> UC11
    Admin --> UC12

    classDef actor fill:#f4f6fa,stroke:#2245d2,stroke-width:2px;
    classDef usecase fill:#e2e8f0,stroke:#64748b,stroke-width:1px;
    class Citizen,Team,Admin actor;
    class UC1,UC2,UC3,UC4,UC5,UC6,UC7,UC8,UC9,UC10,UC11,UC12 usecase;
"@
Generate-Mermaid "01_UseCase_Diagram" $useCase


$architecture = @"
graph TD
    Citizen[Citizen Mobile/Web App] -->|HTTPS| NextJS[Next.js Application]
    Team[Rescue Team Dashboard] -->|HTTPS| NextJS
    Admin[Admin Command Center] -->|HTTPS| NextJS
    
    NextJS -->|Authentication| FirebaseAuth[Firebase Auth]
    NextJS -->|Database Operations| Firestore[(Cloud Firestore)]
    NextJS -->|Image/Video Storage| Storage[Firebase Storage]
    
    NextJS -->|Input Details| Genkit[Genkit AI Flow]
    Genkit -->|Analyze Threat| Gemini[Google Gemini Pro Model]
    Gemini -->|Return Priority Score| Genkit
    Genkit -->|Update DB| Firestore
    
    classDef system fill:#eff6ff,stroke:#2563eb,stroke-width:2px;
    class NextJS,Genkit,Gemini,FirebaseAuth,Firestore,Storage system;
"@
Generate-Mermaid "02_SystemArchitecture_Diagram" $architecture


$sequence = @"
sequenceDiagram
    autonumber
    actor Citizen
    participant Client as Next.js Client
    participant Server as Next.js API
    participant Genkit as Genkit AI
    participant DB as Firestore
    actor Admin
    actor Team as Rescue Team
    
    Citizen->>Client: Submit Distress Ticket
    Client->>Server: POST /api/tickets
    Server->>DB: Save Ticket Initial (Pending)
    Server->>Genkit: assessTicketPriorityFlow()
    Genkit-->>Server: Return Priority (Critical/High)
    Server->>DB: Update Ticket Priority
    DB-->>Admin: Real-time Map Snapshot
    Admin->>DB: Assign Ticket to Team
    DB-->>Team: Notify New Assignment
    Team->>DB: Update Status (In-Progress)
    DB-->>Citizen: Ticket Status Update
"@
Generate-Mermaid "03_Sequence_Diagram" $sequence

$erd = @"
erDiagram
    USERS {
        string id PK
        string role "citizen, team, admin"
        string name
        string email
        string phone
    }
    TICKETS {
        string id PK
        string reporter_id FK
        float latitude
        float longitude
        string emergency_type
        int num_people
        string priority
        string status
        string assigned_team_id FK
    }
    TEAMS {
        string id PK
        string status "Available, Busy"
        float current_lat
        float current_lng
    }
    USERS ||--o{ TICKETS : reports
    TEAMS ||--o{ TICKETS : handles
"@
Generate-Mermaid "04_ERD_Diagram" $erd

$activity = @"
stateDiagram-v2
    [*] --> TicketSubmitted : Citizen Reports Distress
    TicketSubmitted --> AITriage : Server receives data
    AITriage --> PendingAssignment : AI Evaluates Priority
    
    state PendingAssignment {
        [*] --> HighPriority
        [*] --> MediumPriority
        [*] --> LowPriority
    }
    
    PendingAssignment --> TeamAssigned : Admin assigns Team
    PendingAssignment --> TeamAssigned : Auto-assign (Radius)
    TeamAssigned --> Rescuing : Team Accepts Target
    Rescuing --> Closed : Victim Rescued / Operation Over
    Closed --> [*]
"@
Generate-Mermaid "05_Activity_Diagram" $activity


$classDiagram = @"
classDiagram
    class User {
        +String id
        +String name
        +String email
        +String role
        +login()
        +logout()
    }
    class Citizen {
        +reportDistress()
        +trackTicket()
    }
    class RescueTeam {
        +String status
        +Location currentLocation
        +acceptTicket()
        +updateLocation()
    }
    class Admin {
        +verifyTeam()
        +assignTicket()
    }
    class Ticket {
        +String id
        +Location location
        +String emergencyType
        +String priority
        +String status
        +assessPriority(Genkit)
    }
    User <|-- Citizen
    User <|-- RescueTeam
    User <|-- Admin
    Citizen "1" --> "*" Ticket : creates
    RescueTeam "1" --> "*" Ticket : handles
"@
Generate-Mermaid "06_Class_Diagram" $classDiagram

Write-Host "UML Generation Complete!"
