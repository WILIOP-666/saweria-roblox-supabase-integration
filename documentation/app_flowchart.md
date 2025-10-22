flowchart TD
    Start[Start]
    Receive[Receive Saweria Webhook]
    Validate[Validate Signature using SAWERIA_WEBHOOK_SECRET]
    Decision{Signature Valid}
    Insert[Insert into donations Table]
    Trigger[Trigger update_leaderboard Function]
    Notify[Leaderboard Updated]
    Roblox[Roblox Polls Supabase REST API]
    GetD[GET donations Data]
    GetL[GET leaderboard Data]
    Reject[Reject Invalid Webhook]
    Start --> Receive
    Receive --> Validate
    Validate --> Decision
    Decision -->|yes| Insert
    Decision -->|no| Reject
    Insert --> Trigger
    Trigger --> Notify
    Notify --> Roblox
    Roblox --> GetD
    Roblox --> GetL