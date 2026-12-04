local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local v = {
	Snapshot = "RemoteEvent",
	MatchEvents = "RemoteEvent",
	LobbySnapshot = "UnreliableRemoteEvent",
	LobbyEvents = "RemoteEvent",
	ClientState = "UnreliableRemoteEvent",
	Request = "RemoteEvent",
	Announce = "RemoteEvent"
}
local Net = {}

function Net.setup()
	assert(RunService:IsServer(), "Net.setup runs on the server only")
	local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
	remotes.Name = "Remotes"

	for childName, className in v do
		if remotes:FindFirstChild(childName) then
			continue
		end

		local instance = Instance.new(className)
		instance.Name = childName
		instance.Parent = remotes
	end

	remotes.Parent = ReplicatedStorage
end

function Net.get(childName: string)
	assert(v[childName], `Net: unknown remote {childName}`)
	return ReplicatedStorage:WaitForChild("Remotes"):WaitForChild(childName)
end

return Net