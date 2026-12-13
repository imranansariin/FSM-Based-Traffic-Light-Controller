
# FSM Architecture Block Diagram

```mermaid
flowchart TD
    CLK(["Clock"])
    RST(["Reset"])

    subgraph FSM["TRAFFIC LIGHT CONTROLLER"]
        direction TB

        SR["State Register<br/>Stores Current State"]
        TC["Timer / Counter<br/>Controls State Duration"]
        NSL["Next State Logic<br/>Determines Next State"]
        OL["Output Logic<br/>Moore FSM Decoding"]

        SR --> NSL
        TC --> NSL
        NSL --> SR
        SR --> OL
        SR --> TC
    end

    CLK --> SR
    CLK --> TC
    RST --> SR
    RST --> TC

    OL --> NS["North-South Signals<br/>NS_R, NS_Y, NS_G"]
    OL --> EW["East-West Signals<br/>EW_R, EW_Y, EW_G"]

    classDef input fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    classDef logic fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef output fill:#dcfce7,stroke:#16a34a,color:#14532d

    class CLK,RST input
    class SR,TC,NSL,OL logic
    class NS,EW output
```
