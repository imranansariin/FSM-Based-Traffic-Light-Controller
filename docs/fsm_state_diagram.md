
# FSM State-Transition Diagram

```mermaid
flowchart TD
    R(["RESET"]) --> S0

    S0["S0<br/>NS GREEN | EW RED<br/>10 clock cycles"]
    S1["S1<br/>NS YELLOW | EW RED<br/>3 clock cycles"]
    S2["S2<br/>ALL RED<br/>2 clock cycles"]
    S3["S3<br/>NS RED | EW GREEN<br/>10 clock cycles"]
    S4["S4<br/>NS RED | EW YELLOW<br/>3 clock cycles"]
    S5["S5<br/>ALL RED<br/>2 clock cycles"]

    S0 --> S1
    S1 --> S2
    S2 --> S3
    S3 --> S4
    S4 --> S5
    S5 --> S0

    classDef green fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef yellow fill:#fef9c3,stroke:#ca8a04,color:#713f12
    classDef red fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
    classDef reset fill:#dbeafe,stroke:#2563eb,color:#1e3a8a

    class S0,S3 green
    class S1,S4 yellow
    class S2,S5 red
    class R reset
```
