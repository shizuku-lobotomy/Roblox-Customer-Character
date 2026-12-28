-- NPC Preview | local Roblox Studio plugin
local Http = game:GetService("HttpService")
local Run = game:GetService("RunService")
local Market = game:GetService("MarketplaceService")
local endpoint = "http://localhost:18762/studio/"
local session = Http:GenerateGUID(false)
local poll = "next/" .. session .. "?name=" .. Http:UrlEncode(game.Name .. " (" .. game.PlaceId .. ")")
local active = true
local window
plugin.Unloading:Connect(function()
    active = false
    if window then window:Destroy() end
end)
local types = {
    [2] = "p:GraphicTShirt",
    [8] = "a:Hat",
    [11] = "p:Shirt",
    [12] = "p:Pants",
    [17] = "p:Head",
    [18] = "p:Face",
    [27] = "p:Torso",
    [28] = "p:RightArm",
    [29] = "p:LeftArm",
    [30] = "p:LeftLeg",
    [31] = "p:RightLeg",
    [41] = "a:Hair",
    [42] = "a:Face",
    [43] = "a:Neck",
    [44] = "a:Shoulder",
    [45] = "a:Front",
    [46] = "a:Back",
    [47] = "a:Waist",
    [48] = "p:ClimbAnimation",
    [50] = "p:FallAnimation",
    [51] = "p:IdleAnimation",
    [52] = "p:JumpAnimation",
    [53] = "p:RunAnimation",
    [54] = "p:SwimAnimation",
    [55] = "p:WalkAnimation",
    [61] = "e:Emote",
    [64] = "l:TShirt",
    [65] = "l:Shirt",
    [66] = "l:Pants",
    [67] = "l:Jacket",
    [68] = "l:Sweater",
    [69] = "l:Shorts",
    [70] = "l:LeftShoe",
    [71] = "l:RightShoe",
    [72] = "l:DressSkirt",
    [76] = "l:Eyebrow",
    [77] = "l:Eyelash",
    [78] = "p:MoodAnimation",
    [79] = "d:Head",
    [88] = "m:Face",
    [89] = "m:Lip",
    [90] = "m:Eye",
}
local allowed = {}
for _,kind in pairs(types) do allowed[kind] = true end
local function bundleHead(id)
    local data = game:GetService("AssetService"):GetBundleDetailsAsync(id)
    for _,item in ipairs(data.Items) do
        if item.AssetType == "DynamicHead" or item.AssetType == 79 or (not item.AssetType and item.Type=="Asset" and Market:GetProductInfoAsync(item.Id,Enum.InfoType.Asset).AssetTypeId==79) then return item.Id end
    end
    error("Нет динамической головы")
end
local function show(data)
local r15 = data.rig == "R15"
assert(r15 or data.rig == "R6")
local desc = Instance.new("HumanoidDescription")
local skin = Color3.fromRGB(data.rgb[1],data.rgb[2],data.rgb[3])
for _,part in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do desc[part.."Color"]=skin end
if r15 and data.woman then
    desc.Torso,desc.RightArm,desc.LeftArm,desc.LeftLeg,desc.RightLeg=108663375829023,90733951356291,122736314662908,136560844027229,82367844537913
end
local accessories, slots = {}, {}
local layer, makeup = 0, 0
local function equip(id, kind)
    local k, slot = string.match(kind, "^(.):(.+)$")
    if k == "p" or k == "d" then
        assert(not slots[slot], "Дважды выбран тип " .. slot)
        slots[slot] = true
        desc[slot] = id
    elseif k == "e" then
        desc:AddEmote("Emote" .. id, id)
    elseif k == "m" then
        makeup += 1
        local m = Instance.new("MakeupDescription")
        m.AssetId = id
        m.MakeupType = Enum.MakeupType[slot]
        m.Order = makeup
        m.Parent = desc
    else
        local a = {AssetId = id, AccessoryType = Enum.AccessoryType[slot], IsLayered = k == "l"}
        if a.IsLayered then layer += 1 a.Order = layer end
        table.insert(accessories, a)
    end
end
for _,item in ipairs(data.items or {}) do
    local id = tonumber(item.id)
    local kind = item.type
    if not id then
        local bundle = assert(tonumber(string.match(item.id,"^bundle:(%d+)$")))
        id,kind=bundleHead(bundle),"d:Head"
    elseif kind=="auto" then
        kind=types[Market:GetProductInfoAsync(id,Enum.InfoType.Asset).AssetTypeId]
    end
    assert(allowed[kind],"Неизвестный тип предмета")
    assert(r15 or not string.match(kind,"^[ldm]:"),"Нужен R15")
    equip(id,kind)
end
if r15 and not slots.Head and not slots.Face then desc.Head=14488197116 end
if #accessories>0 then desc:SetAccessories(accessories,true) end
local npc=game:GetService("Players"):CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType[data.rig])
if not active or not Run:IsEdit() then npc:Destroy() error("Открой режим редактирования") end
npc.Name=data.name
if data.create == true then
    local camera = workspace.CurrentCamera
    local ray = camera:ViewportPointToRay(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)
    local hit = workspace:Raycast(ray.Origin,ray.Direction*500)
    local point = hit and hit.Position or (ray.Origin + ray.Direction*15)
    local box,size = npc:GetBoundingBox()
    local height = npc:GetPivot().Position.Y - box.Position.Y + size.Y/2
    local position = point + Vector3.new(0,height+0.05,0)
    local toward = Vector3.new(ray.Origin.X-position.X,0,ray.Origin.Z-position.Z)
    npc:PivotTo(toward.Magnitude>0.01 and CFrame.lookAt(position,position+toward) or CFrame.new(position))
    local history = game:GetService("ChangeHistoryService")
    local record = history:TryBeginRecording("NPCBuilderCreate","Создать персонажа")
    if not record then npc:Destroy() error("Не удалось начать запись действия") end
    local ok,err = pcall(function() npc.Parent = workspace end)
    history:FinishRecording(record,ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel)
    if not ok then npc:Destroy() error(err) end
    if window then window:Destroy() window=nil end
    game:GetService("Selection"):Set({npc})
    return
end

local core = game:GetService("CoreGui")
local old = core:FindFirstChild("NPCBuilderPreview")
if old and old:GetAttribute("NPCBuilder") then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "NPCBuilderPreview"
gui:SetAttribute("NPCBuilder", true)
local view = Instance.new("ViewportFrame")
view.AnchorPoint = Vector2.new(0.5, 0.5)
view.Position = UDim2.fromScale(0.5, 0.5)
view.Size = UDim2.fromScale(0.85, 0.85)
view.BackgroundColor3 = Color3.fromRGB(28, 38, 50)
view.Ambient = Color3.fromRGB(200, 200, 200)
view.Parent = gui
local ratio = Instance.new("UIAspectRatioConstraint")
ratio.AspectRatio = 1
ratio.Parent = view
local world = Instance.new("WorldModel")
world.Parent = view
npc:PivotTo(CFrame.new())
npc.Parent = world
local cam = Instance.new("Camera")
cam.FieldOfView = 35
cam.Parent = view
view.CurrentCamera = cam
local angle = 0
local function rotate(step)
    local box, size = npc:GetBoundingBox()
    local target = box.Position - Vector3.new(0, size.Y * 0.065, 0)
    angle += math.rad(step)
    local distance = math.max(size.Y, size.X, size.Z) * 2.2
    local offset = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * distance
    cam.CFrame = CFrame.lookAt(target + offset, target)
end
rotate(0)
local function button(text, x, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromScale(0.30, 0.10)
    b.Position = UDim2.fromScale(x, 0.88)
    b.Text = text
    b.TextSize = 16
    b.ZIndex = 2
    b.Parent = view
    b.Activated:Connect(callback)
end
button("←", 0.03, function() rotate(-30) end)
button("Закрыть", 0.35, function() gui:Destroy() end)
button("→", 0.67, function() rotate(30) end)
window = gui
gui.Parent = core
task.spawn(function()
    for _, delay in ipairs({0.1, 0.3, 0.8, 1.5}) do
        task.wait(delay)
        if not gui.Parent then break end
        rotate(0)
    end
end)
end
local function request(path,method)
    local r=Http:RequestAsync({Url=endpoint..path,Method=method,Headers={["X-NPC-Preview"]="1"},Body=if method=="POST" then "{}" else nil})
    assert(r.Success,tostring(r.StatusCode).." "..r.StatusMessage)
    return Http:JSONDecode(r.Body)
end
task.spawn(function()
    local reported=false
    while active do
        local ok,job=false,nil
        if Run:IsEdit() then ok,job=pcall(request,poll,"GET") end
        if not ok and job and not reported then warn("NPC Preview connection",job) reported=true end
        if active and ok and type(job)=="table" and type(job.id)=="string" and job.id:match("^[%x%-]+$") then
            local success,err=pcall(show,job.data)
            if not success then warn("NPC Preview",err) end
            pcall(request,job.id..(success and "/ready" or "/error"),"POST")
        end
        task.wait(ok and 0.8 or 4)
    end
end)
