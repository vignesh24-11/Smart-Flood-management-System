# CHAPTER 10: IMPLEMENTATION

## 10.1 Core Technology Execution
The implementation phase of FloodGuard Connect involves transcribing the design requirements into active TypeScript code. Utilizing Next.js 15 'Server Actions' and specialized Genkit definitions, the system merges disparate APIs into a cohesive workflow. This chapter dissects the three foundational pillars of the application code.

## 10.2 AI Triage Pipeline (Genkit Integration)
The most significant computational element of the application is the automated priority assessment. Raw string processing is notoriously fragile when handling panicked, misspelled victim text. We solved this utilizing Google's `gemini-1.5-pro` wrapped in a localized Genkit flow. 

**Code Structure (`assess-ticket-priority.ts`)**:
```typescript
import { ai } from '@/ai/genkit';
import { z } from 'genkit';

const AssessTicketPriorityInputSchema = z.object({
  emergencyType: z.string(),
  numberOfPeople: z.number().min(1),
  notes: z.string().optional(),
});

const AssessTicketPriorityOutputSchema = z.object({
  priority: z.enum(['Critical', 'High', 'Medium', 'Low']),
  reasoning: z.string()
});
```

By explicitly defining `AssessTicketPriorityOutputSchema` via Zod, the Genkit AI forces the LLM to return exactly a valid JSON string containing only those predefined `priority` enums. It prevents the model from rambling or outputting unpredictable prose.

**The Prompt Mechanism**:
```typescript
const prompt = ai.definePrompt({
  name: 'assessTicketPriorityPrompt',
  input: { schema: AssessTicketPriorityInputSchema },
  output: { schema: AssessTicketPriorityOutputSchema },
  prompt: `You are an AI assistant specialized in assessing the urgency of flood distress.
Assign a priority level based on the criteria:
- Critical: Immediate life-threatening situation (extreme risk, severe medical).
- High: Significant danger to life or health, major food/water shortage.
- Medium: Non-immediate developing threats.
- Low: Minor inconveniences.
Analyze: Emergency Type: {{{emergencyType}}}, People: {{{numberOfPeople}}}, Notes: {{{notes}}}`
});
```
This prompt acts as the definitive triage engine for the database. By utilizing Handlebars-style template injection `{{{notes}}}`, the system passes sanitized UI inputs directly to the LLM core.

## 10.3 Realtime Event Streaming Database Link
The frontend map components refuse traditional REST API polling requests, opting instead for WebSocket streams utilizing Firebase's realtime SDK to prevent unnecessary HTTP overhead.

Using custom react hooks (`useCollection.ts`), the dashboard executes a perpetual listen state:
```typescript
const q = query(collection(db, 'tickets'), where('status', '!=', 'Closed'));
const unsubscribe = onSnapshot(q, (snapshot) => {
    const freshTickets = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    setTickets(freshTickets);
});
return () => unsubscribe();
```
Because of this `unsubscribe` return, React efficiently detaches database hooks when the commander minimizes the window, preserving Vercel memory cycles.

## 10.4 Leaflet Cartographic Engine Integration
For the visual layer, `react-leaflet` consumes the real-time ticket arrays and projects them over OpenStreetMap tilesets.

The rendering algorithm maps arrays into geospatial components:
```tsx
<MapContainer center={[26.1420, 91.7362]} zoom={13} scrollWheelZoom={true}>
    <TileLayer url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" />
    {tickets.map(ticket => (
        <Marker key={ticket.id} position={[ticket.location.lat, ticket.location.lng]}>
            <Popup>
                <strong>{ticket.priority} Alert</strong><br/>
                {ticket.notes} <br/>
                <Button onClick={() => assignTicket(ticket.id)}>Respond</Button>
            </Popup>
        </Marker>
    ))}
</MapContainer>
```
When a Rescue Unit clicks the popup and triggers the `assignTicket` action, a cloud write executes. Via the `onSnapshot` listener detailed in section 10.3, the marker on every dashboard worldwide shifts color—completing the continuous feedback loop safely without server reloads.
