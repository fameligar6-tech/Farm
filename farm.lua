local Players = game:GetService("Players")    
local RS = game:GetService("ReplicatedStorage")    
    
local player = Players.LocalPlayer    
local money = player:WaitForChild("leaderstats"):WaitForChild("Money")    
local troops = workspace:WaitForChild("Troops")    
local remote = RS.NetworkingContainer.DataRemote    
local currentWave = RS:WaitForChild("MatchData"):WaitForChild("CurrentWave")    
    
-------------------------------------------------    
-- CONFIG    
-------------------------------------------------    
local DARK_PLACE = 150    
    
local SCIENTIST_PLACE = 100    
local SCIENTIST_UPGRADES = {300,600}    
    
local MECH_PLACE = 400    
local MECH_UPGRADES = {300,500,800,1000}    
    
-- TITAN CINEMAMAN    
local TITAN_PLACE = 2000    
local TITAN_UPGRADES = {2000, 4000, 5000, 8000, 15000}    
    
-- MEDIC CAMERAMAN    
local MEDIC_PLACE = 300    
local MEDIC_UPGRADES = {500, 1000, 4000}    
    
-------------------------------------------------    
-- START    
-------------------------------------------------    
repeat task.wait() until currentWave.Value == 1    
task.wait(1.5)    
    
-------------------------------------------------    
-- FUNCIONES    
-------------------------------------------------    
local function waitMoney(amount)    
	while money.Value < amount do    
		money:GetPropertyChangedSignal("Value"):Wait()    
	end    
	task.wait(0.2)    
end    
    
local function countUnits(name)    
	local total = 0    
	for _,v in ipairs(troops:GetChildren()) do    
		if v.Name == name then total += 1 end    
	end    
	return total    
end    
    
local function updateValues(unitName)    
	local index = 0    
	for _,v in ipairs(troops:GetChildren()) do    
		if v.Name == unitName then    
			index += 1    
			local val = v:FindFirstChild("Value") or Instance.new("IntValue")    
			val.Name = "Value"    
			val.Parent = v    
			val.Value = index    
		end    
	end    
end    
    
local function getLatest(unitName)    
	updateValues(unitName)    
	local highest = 0    
	local found = nil    
	for _,v in ipairs(troops:GetChildren()) do    
		if v.Name == unitName then    
			local val = v:FindFirstChild("Value")    
			if val and val.Value > highest then    
				highest = val.Value    
				found = v    
			end    
		end    
	end    
	return found    
end    
    
local function placeRaw(unitName, pos, slot)    
	local args = {[1] = {[1] = {[1] = "\226\129\130\22", [2] = unitName, [3] = pos, [4] = slot}}}    
	remote:FireServer(unpack(args))    
end    
    
local function upgrade(unit)    
	if not unit or not unit.Parent then return end    
	local args = {[1] = {[1] = {[1] = "\226\129\130#", [2] = unit}}}    
	remote:FireServer(unpack(args))    
	task.wait(1)    
end    
    
local function forcePlace(unitName, pos, slot, cost, maxTry)    
	maxTry = maxTry or 25    
	for _ = 1, maxTry do    
		waitMoney(cost)    
		local before = countUnits(unitName)    
		placeRaw(unitName, pos, slot)    
		local t = tick()    
		repeat    
			task.wait(0.25)    
			if countUnits(unitName) > before then    
				task.wait(0.5)    
				return getLatest(unitName)    
			end    
		until tick() - t >= 3    
	end    
	return nil    
end    
    
local function maxUpgrade(unit, costs)    
	if not unit then return end    
	for _, cost in ipairs(costs) do    
		waitMoney(cost)    
		upgrade(unit)    
	end    
end    
    
-------------------------------------------------    
-- POSITIONS    
-------------------------------------------------    
local darkPos = Vector3.new(56.421,16.779,111.509)    
    
local sciPos = {    
	Vector3.new(54.291,16.779,114.556),    
	Vector3.new(57.608,16.779,114.539),    
	Vector3.new(63.014,16.779,114.463),    
	Vector3.new(66.172,16.779,114.452)    
}    
    
local mechPos = {    
	Vector3.new(100.046,19.497,111.382),    
	Vector3.new(89.973,19.497,111.367),    
	Vector3.new(79.124,19.497,112.501),    
	Vector3.new(67.701, 19.497, 110.214)    
}    
    
local titanPos = Vector3.new(59.978, 22.967, 122.169)    
local medicPos = Vector3.new(59.991, 16.779, 124.907)    
    
-------------------------------------------------    
-- DARK + CIENTÍFICOS (inicial)    
-------------------------------------------------    
local dark = forcePlace("DarkSpeakerman", darkPos, 1, DARK_PLACE)    
waitMoney(100) upgrade(dark)    
    
local s1 = forcePlace("ScientistCameraman", sciPos[1], 1, SCIENTIST_PLACE)    
local s2 = forcePlace("ScientistCameraman", sciPos[2], 1, SCIENTIST_PLACE)    
    
waitMoney(200) upgrade(dark)    
    
local s3 = forcePlace("ScientistCameraman", sciPos[3], 1, SCIENTIST_PLACE)    
    
waitMoney(300) upgrade(dark)    
waitMoney(400) upgrade(dark)    
    
local s4 = forcePlace("ScientistCameraman", sciPos[4], 1, SCIENTIST_PLACE)    
    
-- Upgrades iniciales    
waitMoney(300) upgrade(s1) waitMoney(600) upgrade(s1)    
waitMoney(300) upgrade(s2) waitMoney(600) upgrade(s2)    
waitMoney(300) upgrade(s3) waitMoney(600) upgrade(s3)    
waitMoney(300) upgrade(s4)    
    
print("✅ Dark + Científicos iniciales completados")    
    
-------------------------------------------------    
-- MECHS (Uno por uno)    
-------------------------------------------------    
print("🤖 Colocando y mejorando Mechs uno por uno...")    
    
local mechs = {}    
for i, pos in ipairs(mechPos) do    
	local mech = forcePlace("MechCameraman", pos, 1, MECH_PLACE)    
	if mech then    
		table.insert(mechs, mech)    
		maxUpgrade(mech, MECH_UPGRADES)    
		print("✅ Mech "..i.." colocado y maxeado")    
	end    
	task.wait(0.8)    
end    
    
-------------------------------------------------    
-- UPGRADE EXTRA CIENTÍFICOS (Después de los Mechs)    
-------------------------------------------------    
print("🔧 Mejorando Científicos adicionales...")    
    
-- Primeros 3 científicos hasta 2000    
waitMoney(1000) upgrade(s1)    
waitMoney(2000) upgrade(s1)    
    
waitMoney(1000) upgrade(s2)    
waitMoney(2000) upgrade(s2)    
    
waitMoney(1000) upgrade(s3)    
waitMoney(2000) upgrade(s3)    
    
-- 4to científico (600 → 1000 → 2000)    
waitMoney(1000) upgrade(s4)    
waitMoney(2000) upgrade(s4)    
    
print("✅ Todos los científicos mejorados (3 hasta 2000 + s4 hasta 2000)")    
    
-------------------------------------------------    
-- MECH EXTRA    
-------------------------------------------------    
print("🤖 Colocando Mech extra...")    
    
local extraMechPos = Vector3.new(87.676, 19.497, 166.584)    
    
local extraMech = forcePlace("MechCameraman", extraMechPos, 1, MECH_PLACE)    
    
if extraMech then    
	maxUpgrade(extraMech, MECH_UPGRADES)    
	print("✅ Mech extra maxeado")    
end    
 -------------------------------------------------  
-- SEGUNDO MECH EXTRA  
-------------------------------------------------  
print("🤖 Colocando segundo Mech extra...")  
  
local extraMechPos2 = Vector3.new(59.448, 19.497, 161.967)  
  
local extraMech2 = forcePlace("MechCameraman", extraMechPos2, 1, MECH_PLACE)  
  
if extraMech2 then  
	maxUpgrade(extraMech2, MECH_UPGRADES)  
	print("✅ Segundo Mech extra maxeado")  
end  
   
-------------------------------------------------    
-- TITAN + MEDIC (Intercalado)    
-------------------------------------------------    
print("⏳ Colocando Titan Cinemaman y Medic Cameraman...")    
    
local titan = forcePlace("TitanCinemaman", titanPos, 1, TITAN_PLACE)    
local medic = forcePlace("MedicCameraman", medicPos, 1, MEDIC_PLACE)    
    
print("🔄 Iniciando upgrades intercalados...")  
  
-- 2 upgrades Titan  
waitMoney(2000) upgrade(titan)  
waitMoney(4000) upgrade(titan)  
  
-- 1 upgrade Medic  
waitMoney(500) upgrade(medic)  
  
-- 2 upgrades Titan  
waitMoney(5000) upgrade(titan)  
waitMoney(8000) upgrade(titan)  
  
-- 1 upgrade Medic  
waitMoney(1000) upgrade(medic)  
  
-- Último Titan  
waitMoney(15000) upgrade(titan)  
  
-- Último Medic  
waitMoney(4000) upgrade(medic)    
    
print("✅ Titan y Medic completados")   
  
-------------------------------------------------  
-- SEGUNDO TITAN  
-------------------------------------------------  
print("🎬 Colocando segundo Titan Cinemaman...")  
  
local titanPos2 = Vector3.new(80.656, 22.967, 121.293)  
  
local titan2 = forcePlace("TitanCinemaman", titanPos2, 1, TITAN_PLACE)  
  
if titan2 then  
	print("🔄 Mejorando segundo Titan...")  
  
	waitMoney(2000) upgrade(titan2)  
	waitMoney(4000) upgrade(titan2)  
	waitMoney(5000) upgrade(titan2)  
	waitMoney(8000) upgrade(titan2)  
	waitMoney(15000) upgrade(titan2)  
  
	print("✅ Segundo Titan maxeado")  
end
  
-------------------------------------------------
-- TERCER TITAN
-------------------------------------------------
print("🎬 Colocando tercer Titan Cinemaman...")

local titanPos3 = Vector3.new(60.366, 22.967, 135.493)

local titan3 = forcePlace("TitanCinemaman", titanPos3, 1, TITAN_PLACE)

if titan3 then
	print("🔄 Mejorando tercer Titan...")

	waitMoney(2000) upgrade(titan3)
	waitMoney(4000) upgrade(titan3)
	waitMoney(5000) upgrade(titan3)
	waitMoney(8000) upgrade(titan3)
	waitMoney(15000) upgrade(titan3)

	print("✅ Tercer Titan maxeado")
end
   
print("🎉 Todo completado!")