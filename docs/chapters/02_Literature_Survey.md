# CHAPTER 2: LITERATURE SURVEY

## 2.1 Introduction
Disaster management and geospatial flood tracking have emerged as actively researched topics at the intersection of public safety and artificial intelligence. Over the past decade, the field has witnessed a decisive shift from reactive, manual reporting systems toward data-driven, automated approaches capable of large-scale generalization. Simultaneously, the Internet of Things (IoT) hardware community and software ML communities have begun exploring whether AI principles can confer measurable advantages for dispatch tasks that challenge classical logistics. This chapter surveys the body of literature most directly relevant to the FloodGuard Connect project, spanning predictive flood modeling, Natural Language Processing (NLP) in emergency distress signals, geographical routing optimization, and modern web architectures.

The survey is organized around four principal themes. The first concerns real-time sensor integration and the creation of standardized flood benchmarks. The second addresses the theoretical foundation for applying generic text analysis (LLMs) to prioritize distress calls. The third examines traditional geospatial mappings versus dynamic web maps in emergency situations. The fourth covers the nascent application of serverless architectures (like Next.js and Firebase) to ensure 99.9% uptime in catastrophic scenarios.

## 2.2 Paper-wise Review

**Paper 1: Towards Intelligent Flood Detection Systems Using IoT and Cloud Computing**
_Authors: N. Sharma & P. Singh (2020)_
This paper introduces a watershed dataset and architecture combining low-cost IoT ultrasonic sensors with an AWS backend to detect rising flood levels. The authors address the gap in early warning telemetry by creating an ensemble model of water flow metrics. While the paper solidly establishes the necessity of real-time cloud computing, it strictly focuses on measuring the flood itself—not the subsequent rescue operations. The current project (FloodGuard Connect) builds upon this framework by assuming the flood has occurred, prioritizing the human element (the distress signals resulting from the flood context mapped by systems like Sharma's).

**Paper 2: Leveraging Natural Language Processing for Emergency Triage in Social Media**
_Authors: M. Imran et al. (2018)_
This benchmark paper details attempts to scrape Twitter (now X) and Facebook feeds using basic keyword matching (e.g., "help", "stranded", "water") during hurricanes to identify distress signals. The authors implemented classical NLP support vector machines (SVM) and achieved a 78% accuracy in separating genuine crisis signals from news reporting noise. The central challenge identified was the "generalization gap": models trained on historical cyclone language frequently fail on new events with structural differences. FloodGuard Connect overcomes this by bypassing public social media and providing a direct structural form, processed by a zero-shot multi-modal capability (Gemini Genkit) which effortlessly handles varied emergency descriptions without rigid training sets.

**Paper 3: Dynamic Geospatial Routing in Post-Disaster Urban Environments**
_Authors: J. Li & K. Zhang (2021)_
This paper establishes the theoretical foundation for dynamic route-finding when standard roads are submerged. The authors use topological algorithms (like A* and Dijkstra's) implemented over static satellite grids. They prove that real-time updating of map edge weights significantly improves rescue traversal speeds over pre-calculated grid maps. FloodGuard Connect integrates this theoretical advantage empirically into a React-Leaflet interface. Instead of a standalone desktop GIS tool, our mapping solution provides on-the-water rescue teams a live, shared spatial awareness.

**Paper 4: Serverless Computing for High-Availability Disaster Applications**
_Authors: A. Fox et al. (2022)_
This paper evaluates the transition from monolith monolithic web servers (which crash under sudden panic-traffic spikes) to elastic, serverless functions (e.g., Vercel, Firebase). Fox evaluates latency and cold-start times during simulated regional crises. The paper concludes that event-driven NoSQL architectures are the only viable path for uninterrupted uptime when massive geographic regions flood. This operational insight dictated the strict use of Next.js and Cloud Firestore in FloodGuard Connect.

## 2.3 Summary of Literature Review

| S.No | Title & Authors | Methodology | Strengths | Weakness | Relevance to FloodGuard |
|------|-----------------|-------------|-----------|----------|-----------------------|
| 01 | Intelligent Flood Detection Systems Using IoT (Sharma, 2020) | Cloud architecture for aggregating ultrasonic sensor telemetry to predict floods. | High scalability; introduces cloud dependency as a viable solution. | Lacks a human reporting mechanism; completely ignores rescue logistics. | Validates using cloud storage (Firebase) but proves the need for human-centric tracking. |
| 02 | NLP for Emergency Triage in Social Media (Imran, 2018) | SVM classifiers on scraped tweet strings to find distress keywords. | Early proof of AI separating noise from genuine emergencies. | Susceptible to sarcasm, news bots, and lacks native geographical coordinates. | Shows necessity of our Genkit AI triage model working on *direct* reports. |
| 03 | Dynamic Geospatial Routing (Li & Zhang, 2021) | A* pathfinding over dynamically generated hazard maps. | Reduces travel time statistically in simulations. | No real-time frontend for execution by mobile rescue units. | Supports our implementation of interactive vector maps (Leaflet JS). |
| 04 | Serverless Computing for Disaster Apps (Fox, 2022) | Comparison of monolith vs serverless up-scaling under heavy DDOS/Panic loads. | Real-world metric validation of zero downtime during traffic spikes. | General computing approach, no specific AI or mapping integrations. | Justifies our foundational choice of Vercel/Next.js hosting for rapid resilience. |
