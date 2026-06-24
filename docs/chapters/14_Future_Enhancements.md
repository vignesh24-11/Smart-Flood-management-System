# CHAPTER 14: FUTURE ENHANCEMENTS

While FloodGuard Connect offers a robust MVP for regional deployment, the roadmap for iterative improvement heavily concerns localized IoT integrations and offline survivability.

## 14.1 Offline PWA capabilities (Mesh Networking)
Currently, a citizen ticket fundamentally requires an active cellular connection to reach the Next.js API route. When cell towers collapse during a hurricane, the system struggles. Future iterations will research integrating Bluetooth Low Energy (BLE) Mesh Networking (e.g., Apple's Find My Network or Google's Mesh protocols). A citizen without internet could bluetooth their encrypted distress ticket to a neighbor 100 feet away, who bounces it down the street until it reaches a user with an active connection, where it finally uploads to the Firestore.

## 14.2 Multi-modal LLM Camera Analytics
While Genkit is configured to accept image arrays, future implementations will heavily lean into computer vision. Instead of simply parsing the text note, the Gemini model will evaluate uploaded photos of the floodwater. By comparing the water height against known architectural objects (doorframes, vehicles) present in the photo, the AI will automatically measure the volume and depth of the flood in that specific sector, providing topographical data to administrators.

## 14.3 Drone Swarm API Dispatch
Instead of routing tickets purely to human motorboat dashboards, the API layer could be expanded to export `Critical` coordinates directly to automated aerial drones. A drone could launch, fly to the precise GPS vector autonomously, and drop a payload (e.g., life jacket, radio, rations) minutes before a human boat can navigate the submerged debris.

## 14.4 Multilingual Genkit Expansion
The Genkit prompt currently targets English strings. While the Gemini LLM inherently understands dozens of languages, explicitly prompting the model to accept colloquial dialects (like Hindi/Telugu transliterated into English characters via SMS shorthand) will drastically widen the platform's viability in rural global zones.
