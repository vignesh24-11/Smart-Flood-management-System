# CHAPTER 11: SOFTWARE TESTING

## 11.1 Introduction to Software Testing
A disaster management platform cannot afford beta-testing in production. Lives depend heavily on the software behaving predictably under variable inputs and tremendous load. Consequently, the FloodGuard Connect software suite undergoes rigorous multi-tiered testing protocols before simulated or real deployments. The primary objectives are to validate structural code integrity, guarantee the uptime of serverless functions, and verify the accuracy of the Genkit AI triage decisions.

## 11.2 Types of Testing Executed

### 11.2.1 Unit Testing
Unit tests isolate the smallest components of the React codebase and the backend utility functions to prove that they function autonomously.
- **Component Rendering**: We tested individual React elements (e.g., `Button`, `FormField`) to ensure they successfully render without DOM crashing.
- **Form Validation**: Used unit tests against the Zod schema enforcing the Distress Ticket. Specifically verified that passing null values or strings into the `numberOfPeople` required-integer field successfully triggered localized UI error messages blocking the POST request to Firebase.
- **Payload Formatting**: Ensures that when GPS coordinates are unavailable, the default location fallback gracefully handles the `lat`/`lng` variables to avoid mapping null pointers in Leaflet.

### 11.2.2 Integration Testing
Integration testing validates the pipelines connecting the localized Next.js frontend to the overarching cloud infrastructure (Firebase & Genkit).
- **Firebase Auth Handshake**: Evaluated the transition of tokens. Confirmed that a Citizen user attempting to navigate directly to the `/admin` URL string is immediately redirected to a `403 Access Denied` state because their Session Token lacks the appropriate Custom Claims configuration.
- **Genkit API Hook**: Tested the async flow where the client waits for the Gemini AI. Validated scenario handling where if the Gemini API drops the connection or hallucinates non-JSON due to extreme temperatures, the Next.js `assess-ticket-priority.ts` catch block correctly assigns a baseline Priority of `Medium` instead of letting the ticket disappear into a 500 Server Error void.

### 11.2.3 System (End-to-End) Testing
System testing simulates the full scope of a disaster response. We evaluate the application precisely as end-users observe it.
- **Multi-Client State Syncing**: The most critical UI test. Opened three separate browser profiles (Citizen Safari Mobile, Rescue Team Chrome, Admin Edge desktop). Submitted a ticket on Safari; measured the latency for the RED ticket map icon to instantiate on both the Team and Admin screens (average 1.2 seconds global propagation delay).
- **Concurrent Rescue Claiming**: Evaluated race conditions. What happens if Rescue Unit A and Rescue Unit B click "Accept Ticket" at the exact same millisecond? The system was tested to utilize Firebase Transaction locks. The first payload claims the ticket; the second payload receives a polite UX block: "Ticket already claimed by another unit."

### 11.2.4 Usability Testing (UX)
Subject-matter experts evaluated the user interface mapping.
- Validated that the tap-targets for buttons are massive, accommodating shaky hands or gloves.
- Verified contrast ratios against WCAG 2.1 AAA standards; the Red "Critical" tickets vividly juxtapose against the muted Green mapping tiles to draw the human eye immediately.
- Confirmed that the "Grant Location Access" popup functions cleanly without infinite reloading loops if a user misclicks 'Deny'.

## 11.3 AI Triage Accuracy Testing
Testing the Genkit integration requires non-traditional inputs. We fed the underlying `assessTicketPriorityPrompt` 100 historical distress transcripts from the 2018 Kerala Floods and logged the `Priority` and `Reasoning` outputs.
- **False Negative Prevention**: The prompt heavily biases towards classifying ambiguous notes as "High". A false positive (sending a boat to a wet basement erroneously marked as "High") wastes fuel; a false negative (categorizing a trapped asthma patient as "Low") costs lives. The tests confirmed the LLM aggressively protects human life over strict accuracy in ambiguous texts.
