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

$sdlc = @"
flowchart TD
    Req[1. Requirement Analysis & Planning] --> Design[2. System Architecture & UI Design]
    Design --> Prototyping[3. AI & Map Prototyping]
    Prototyping --> Dev[4. Full-Stack Development Next.js + Firebase]
    Dev --> Test[5. Integration & Security Testing]
    Test --> Deploy[6. Deployment to Cloud]
    Deploy --> Maint[7. Maintenance & Model Retraining]
    Maint -.Agile Iteration.-> Req

    classDef stage fill:#f8fafc,stroke:#0ea5e9,stroke-width:2px,color:#0f172a;
    class Req,Design,Prototyping,Dev,Test,Deploy,Maint stage;
"@
Generate-Mermaid "07_SDLC_Diagram" $sdlc

$objectDiagram = @"
classDiagram
    class citizen123 {
        <<Object>>
        id: "c_9982"
        role: "citizen"
        name: "Rahul M"
        locationContext: "Assam"
    }
    class ticket456 {
        <<Object>>
        id: "t_4501"
        status: "Critical"
        emergencyType: "Trapped on Roof"
        latLng: [26.1420, 91.7362]
        people: 4
    }
    class teamAlpha {
        <<Object>>
        id: "tm_001"
        status: "InTransit"
        vehicle: "Motorboat"
        capacity: 8
    }

    citizen123 -- ticket456 : reports
    teamAlpha -- ticket456 : handles/assigned_to
"@
Generate-Mermaid "08_Object_Diagram" $objectDiagram

$stateChart = @"
stateDiagram-v2
    [*] --> Pending : Submit Ticket (Citizen)
    Pending --> AI_Evaluating : System triggers Genkit
    AI_Evaluating --> Unassigned : Priority Assigned (Critical/High/Medium/Low)
    
    Unassigned --> Assigned : Admin/System Dispatch
    Unassigned --> Cancelled : Invalid Request
    
    Assigned --> InTransit : Team Accepts Target
    InTransit --> AtLocation : Team Arrives
    AtLocation --> Rescuing : Operation Started
    Rescuing --> Closed : Victims Secured
    Closed --> [*]
    Cancelled --> [*]
"@
Generate-Mermaid "09_StateChart_Diagram" $stateChart

$deployment = @"
flowchart TD
    subgraph Client End Devices
        M1[Citizen Smartphone\nWeb/Mobile App]
        W1[Team Tablet\nRescue Dashboard]
        A1[Admin PC\nCommand Center]
    end
    
    subgraph Edge / Hosting Level
        VercelEdge[Vercel Edge Network\nRouting & SSR]
    end
    
    subgraph Application Tier
        N1[Next.js Serverless Functions\nNode.js Environment]
        Gen[Genkit AI Orchestration]
    end
    
    subgraph External Cloud Services
        Gemini[Google Gemini Pro API]
        Auth[Firebase Authentication]
        FS[(Firestore NoSQL DB)]
        Store[(Firebase Cloud Storage)]
    end
    
    M1 <-->|HTTPS| VercelEdge
    W1 <-->|HTTPS| VercelEdge
    A1 <-->|HTTPS| VercelEdge
    
    VercelEdge <-->|Internal Trigger| N1
    N1 <-->|Process Request| Gen
    Gen <-->|RPC Call| Gemini
    
    N1 <-->|Verification| Auth
    N1 <-->|Real-time Data Sync| FS
    M1 -.->|Direct Image Upload| Store
    
    classDef hardware fill:#f1f5f9,stroke:#475569,stroke-width:2px;
    classDef software fill:#eff6ff,stroke:#2563eb,stroke-width:2px;
    class M1,W1,A1 hardware;
    class VercelEdge,N1,Gen,Gemini,Auth,FS,Store software;
"@
Generate-Mermaid "10_Deployment_Diagram" $deployment

Write-Host "Additional UML Generation Complete!"
