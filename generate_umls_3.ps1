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
    Req["1. Requirement Analysis and Planning"] --> Design["2. System Architecture and UI Design"]
    Design --> Prototyping["3. AI and Map Prototyping"]
    Prototyping --> Dev["4. Full-Stack Development"]
    Dev --> Test["5. Integration and Security Testing"]
    Test --> Deploy["6. Deployment to Cloud"]
    Deploy --> Maint["7. Maintenance and Retraining"]
    Maint -.->|"Agile Iteration"| Req

    classDef stage fill:#f8fafc,stroke:#0ea5e9,stroke-width:2px,color:#0f172a;
    class Req,Design,Prototyping,Dev,Test,Deploy,Maint stage;
"@
Generate-Mermaid "07_SDLC_Diagram" $sdlc

$objectDiagram = @"
classDiagram
    class citizen123 {
        <<Object>>
        +String id 
        +String role
        +String name
        +String locationContext
    }
    class ticket456 {
        <<Object>>
        +String status
        +String emergencyType
        +Number people
    }
    class teamAlpha {
        <<Object>>
        +String status
        +String vehicle
        +Number capacity
    }

    citizen123 -- ticket456 : reports
    teamAlpha -- ticket456 : handles/assigned_to
"@
Generate-Mermaid "08_Object_Diagram" $objectDiagram
