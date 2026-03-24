# ROBLLIST Vote Reward - Lua SDK

> Recommend a game, automatically receive in-game rewards!
> 내 서버를 추천시키고, 상단에 노출시켜보세요! 서버 내 추천보상도 지급됩니다!

## What is this?

A free Lua module that automatically delivers in-game rewards to players who vote for your game on [ROBLLIST](https://www.robllist.com).

When a player votes for your game on ROBLLIST → reward data is written to your DataStore via Roblox Open Cloud API → this module reads it and delivers the reward in-game.

## Quick Start

### 1. Register your game on ROBLLIST
- Go to [robllist.com/creator/register](https://www.robllist.com/creator/register)
- Login with Discord → Enter Place ID → Verify ownership → Register

### 2. Set up Vote Reward
- Go to [Creator Center](https://www.robllist.com/creator) → Your game → Vote Reward Settings
- Enter your Roblox Open Cloud API Key ([Get one here](https://create.roblox.com/dashboard/credentials))
- Set reward type and amount → Save

### 3. Install the Lua Module
1. In Roblox Studio, create a **ModuleScript** in `ServerScriptService`
2. Name it `RobllistVoteReward`
3. Paste the contents of [`RobllistVoteReward.lua`](./RobllistVoteReward.lua)

### 4. Create the Handler Script
Create a **Script** in `ServerScriptService`:

```lua
local RobllistVoteReward = require(script.Parent.RobllistVoteReward)

RobllistVoteReward.SetConfig({
    Debug = true,
    CheckInterval = 30,
})

RobllistVoteReward.SetRewardCallback(function(player, reward)
    -- reward.rewardType = "Coins", "Gems", etc.
    -- reward.rewardAmount = 100, 500, etc.

    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return false end

    local currency = leaderstats:FindFirstChild("Coins")
    if currency then
        currency.Value = currency.Value + (reward.rewardAmount or 100)
        return true -- success
    end

    return false -- retry next cycle
end)
```

### 5. Enable Studio API Access
`File → Experience Settings → Security → Enable Studio Access to API Services`

## How It Works

```
Player votes on ROBLLIST
    ↓
ROBLLIST writes to your DataStore via Open Cloud API
    ↓
Lua module polls DataStore every 30 seconds
    ↓
Detects pending reward → calls your callback
    ↓
You give coins/items → module marks as claimed
```

## API Reference

| Function | Description |
|----------|-------------|
| `SetConfig(config)` | Configure DataStore name, check interval, debug mode |
| `SetRewardCallback(fn)` | Define how rewards are delivered to players |
| `CheckPlayer(player)` | Manually trigger reward check for a player |

### Config Options

| Key | Default | Description |
|-----|---------|-------------|
| `DataStoreName` | `"ROBLLIST_VoteRewards"` | Must match ROBLLIST settings |
| `CheckInterval` | `30` | Seconds between DataStore polls |
| `Debug` | `false` | Print debug logs to Output |

### Reward Object

```lua
reward.orderId          -- Unique vote ID
reward.robloxUserId     -- Player's Roblox User ID
reward.rewardType       -- "Coins", "Gems", etc. (set by creator)
reward.rewardAmount     -- 100, 500, etc. (set by creator)
reward.rewardDescription -- "Coins 100개" (display text)
reward.votedAt          -- ISO timestamp
reward.claimed          -- boolean
```

## FAQ

**Q: What if the player isn't online when they vote?**
A: Rewards are stored in DataStore. They'll be delivered next time the player joins.

**Q: What if delivery fails?**
A: The module retries every check cycle until successful.

**Q: Can I change the DataStore name?**
A: Yes, just make sure it matches in both ROBLLIST settings and your Lua config.

**Q: Is it free?**
A: Yes, completely free. MIT License.

## Links

- 🌐 [ROBLLIST Website](https://www.robllist.com)
- 📝 [Register Your Game](https://www.robllist.com/creator/register)
- 📖 [Developer Guide](https://www.robllist.com/developer)
- 🎮 [Creator Center](https://www.robllist.com/creator)

## License

MIT License - Use it however you want.
