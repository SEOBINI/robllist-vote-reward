--[[
	ROBLLIST Vote Reward SDK
	https://robllist.com/developer

	유저가 ROBLLIST에서 게임을 추천하면 자동으로
	DataStore에 보상 정보가 기록됩니다.
	이 모듈은 해당 보상을 감지하고 지급합니다.

	사용법:
	1. ServerScriptService에 이 모듈을 넣으세요
	2. 아래 설정을 수정하세요
	3. onRewardClaimed 콜백에서 보상 지급 로직을 작성하세요
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local RobllistVoteReward = {}

-- ⚙️ 설정 (수정 필요)
local CONFIG = {
	DataStoreName = "ROBLLIST_VoteRewards", -- ROBLLIST 설정과 동일하게
	CheckInterval = 30, -- 보상 확인 주기 (초)
	Debug = false, -- 디버그 로그 출력
}

-- 📦 DataStore
local rewardStore = DataStoreService:GetDataStore(CONFIG.DataStoreName)

-- 보상 지급 콜백 (게임 제작자가 구현)
-- @param player: Player 객체
-- @param reward: { orderId, rewardType, rewardAmount, rewardDescription, votedAt }
-- @return boolean: 지급 성공 여부
local function onRewardClaimed(player, reward)
	--[[
		⚠️ 이 함수를 수정하세요!

		reward.rewardType = 크리에이터가 설정한 재화 이름 (예: "코인", "골드", "젬")
		reward.rewardAmount = 지급할 수량 (예: 100, 500)

		예시: leaderstats 코인 지급
		local leaderstats = player:FindFirstChild("leaderstats")
		if leaderstats then
			local coins = leaderstats:FindFirstChild("Coins")
			if coins then
				coins.Value = coins.Value + (reward.rewardAmount or 100)
				return true
			end
		end
		return false
	]]

	-- 기본: 디버그 메시지만 출력
	if CONFIG.Debug then
		print("[ROBLLIST] 보상 지급 요청:", player.Name, reward.rewardType)
	end

	-- TODO: 여기에 보상 지급 로직을 구현하세요
	warn("[ROBLLIST] onRewardClaimed 함수를 구현해주세요!")
	return false
end

-- 내부: 플레이어의 미수령 보상 확인 및 지급
local function checkAndDeliverRewards(player)
	local userId = player.UserId
	local entryKey = "pending_" .. tostring(userId)

	local success, data = pcall(function()
		return rewardStore:GetAsync(entryKey)
	end)

	if not success then
		if CONFIG.Debug then
			warn("[ROBLLIST] DataStore 읽기 실패:", data)
		end
		return
	end

	if not data then return end

	-- 배열 형태의 보상 목록
	local rewards = data
	if type(rewards) ~= "table" then return end

	-- 단일 보상인 경우 배열로 변환
	if rewards.orderId then
		rewards = { rewards }
	end

	local remaining = {}
	local changed = false

	for _, reward in ipairs(rewards) do
		if not reward.claimed then
			local delivered = onRewardClaimed(player, reward)
			if delivered then
				reward.claimed = true
				changed = true
				if CONFIG.Debug then
					print("[ROBLLIST] 보상 지급 완료:", player.Name, reward.orderId)
				end
			else
				table.insert(remaining, reward)
			end
		end
	end

	-- 모든 보상이 처리됨 → 엔트리 삭제
	if changed then
		local unclaimed = {}
		for _, reward in ipairs(rewards) do
			if not reward.claimed then
				table.insert(unclaimed, reward)
			end
		end

		pcall(function()
			if #unclaimed == 0 then
				rewardStore:RemoveAsync(entryKey)
			else
				rewardStore:SetAsync(entryKey, unclaimed)
			end
		end)
	end
end

-- 플레이어 입장 시 즉시 확인
Players.PlayerAdded:Connect(function(player)
	if CONFIG.Debug then
		print("[ROBLLIST] 플레이어 입장, 보상 확인:", player.Name)
	end
	task.delay(2, function()
		if player.Parent then
			checkAndDeliverRewards(player)
		end
	end)
end)

-- 주기적 확인
task.spawn(function()
	while true do
		task.wait(CONFIG.CheckInterval)
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(function()
				checkAndDeliverRewards(player)
			end)
		end
	end
end)

-- 공개 API
function RobllistVoteReward.SetConfig(config)
	for key, value in pairs(config) do
		if CONFIG[key] ~= nil then
			CONFIG[key] = value
		end
	end
	-- DataStore 재생성
	rewardStore = DataStoreService:GetDataStore(CONFIG.DataStoreName)
end

function RobllistVoteReward.SetRewardCallback(callback)
	onRewardClaimed = callback
end

function RobllistVoteReward.CheckPlayer(player)
	checkAndDeliverRewards(player)
end

if CONFIG.Debug then
	print("[ROBLLIST] Vote Reward SDK 로드 완료")
end

return RobllistVoteReward
