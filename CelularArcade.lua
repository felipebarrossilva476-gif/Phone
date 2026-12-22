-- Celular Arcade Neon (Delta mobile)
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Http = game:GetService("HttpService")

local rgb = Color3.fromRGB
local BG, DARK, BRANCO = rgb(18,18,30), rgb(8,8,16), rgb(255,255,255)
local CIANO, ROSA, ROXO = rgb(0,200,230), rgb(255,60,150), rgb(130,70,255)
local AMARELO, VERDE = rgb(255,200,40), rgb(50,220,120)
local NOME, ARQ = "CelularArcade", "celular_arcade.json"

local best = {}
pcall(function() best = Http:JSONDecode(readfile(ARQ)) end)
local function salvar() pcall(function() writefile(ARQ, Http:JSONEncode(best)) end) end
local function record(nome, pts)
	if pts > (best[nome] or 0) then best[nome] = pts; salvar() end
	return best[nome] or 0
end

local function new(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = pai
	return o
end
local function canto(o, r) new("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
local function box(pai, x, y, w, h, cor, r)
	local f = new("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = cor, BorderSizePixel = 0}, pai)
	if r then canto(f, r) end
	return f
end
local function label(pai, txt, x, y, w, h, tam)
	return new("TextLabel", {Position = UDim2.fromOffset(x or 8, y or 3), Size = UDim2.fromOffset(w or 344, h or 14),
		BackgroundTransparency = 1, Text = txt or "", TextColor3 = BRANCO, Font = Enum.Font.GothamBold,
		TextSize = tam or 12}, pai)
end
local function botao(pai, txt, x, y, w, h, cor, fn)
	local b = new("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = cor, BorderSizePixel = 0, Text = txt, TextColor3 = BRANCO,
		Font = Enum.Font.GothamBold, TextSize = 13}, pai)
	canto(b, 10)
	if fn then b.Activated:Connect(fn) end
	return b
end
local function obj(pai, x, y, w, h, cor, r)
	return {f = box(pai, x, y, w, h, cor, r), x = x, y = y, w = w, h = h}
end
local function mover(o) o.f.Position = UDim2.fromOffset(o.x, o.y) end
local function bateu(a, b) return a.x < b.x+b.w and b.x < a.x+a.w and a.y < b.y+b.h and b.y < a.y+a.h end

-- arraste (toque e mouse)
local function arrastar(g, inicio, mexeu, fim)
	g.InputBegan:Connect(function(i)
		local t = i.UserInputType
		if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then return end
		local start, mouse, c = i.Position, nil, nil
		inicio()
		if t == Enum.UserInputType.MouseButton1 then
			mouse = UIS.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement then mexeu(m.Position - start) end
			end)
		end
		c = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				c:Disconnect()
				if mouse then mouse:Disconnect() end
				if fim then fim() end
			elseif not mouse then
				mexeu(i.Position - start)
			end
		end)
	end)
end

pcall(function() game:GetService("CoreGui")[NOME]:Destroy() end)
pcall(function() Players.LocalPlayer.PlayerGui[NOME]:Destroy() end)
local gui = new("ScreenGui", {Name = NOME, ResetOnSpawn = false, DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
if not pcall(function() gui.Parent = game:GetService("CoreGui") end) then
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local phone = box(gui, 0, 0, 180, 330, BG, 22)
phone.AnchorPoint = Vector2.new(.5, .5)
phone.Position = UDim2.fromScale(.72, .5)
phone.Active = true
new("UIStroke", {Color = CIANO, Thickness = 2}, phone)
local escala = new("UIScale", {}, phone)
local barra = botao(phone, "≡", 14, 4, 90, 20, BG)
local tela = box(phone, 8, 28, 164, 260, DARK, 8)
tela.ClipsDescendants = true

local pos
arrastar(barra, function() pos = phone.Position end,
	function(d) phone.Position = pos + UDim2.fromOffset(d.X, d.Y) end)

local mini = botao(gui, "📱", 0, 0, 46, 46, ROXO)
mini.Position = UDim2.new(0, 12, .4, 0)
mini.TextSize = 24
mini.Visible = false
local mp, andou
arrastar(mini, function() mp = mini.Position; andou = false end,
	function(d)
		if d.Magnitude > 8 then andou = true end
		mini.Position = mp + UDim2.fromOffset(d.X, d.Y)
	end,
	function() if not andou then phone.Visible = true; mini.Visible = false end end)

local atualizar, atual, abrir, home

local function limpar()
	atualizar = nil
	for _, c in ipairs(tela:GetChildren()) do
		if not c:IsA("UICorner") then c:Destroy() end
	end
end

local function anim(o, props)
	TweenService:Create(o, TweenInfo.new(.25, Enum.EasingStyle.Quad), props):Play()
end

local homeBtn = botao(phone, "⌂", 73, 292, 34, 34, ROXO, function() home() end)
homeBtn.TextSize = 22

local function layout(deitado)
	local w, h, sw, sh, hx, hy = 180, 330, 164, 260, 73, 292
	if deitado then w, h, sw, sh, hx, hy = 420, 256, 360, 220, 376, 120 end
	local vp = workspace.CurrentCamera.ViewportSize
	anim(phone, {Size = UDim2.fromOffset(w, h)})
	anim(tela, {Size = UDim2.fromOffset(sw, sh)})
	anim(homeBtn, {Position = UDim2.fromOffset(hx, hy)})
	anim(escala, {Scale = math.min(1.4, vp.X*.6/w, vp.Y*.8/h)})
end

local function fim(nome, pts)
	atualizar = nil
	local o = box(tela, 80, 55, 200, 110, BG, 12)
	o.ZIndex = 20
	new("UIStroke", {Color = ROSA, Thickness = 2}, o)
	label(o, "FIM DE JOGO\nPontos: "..pts.."  •  Recorde: "..record(nome, pts), 0, 8, 200, 50, 13)
	botao(o, "Jogar de novo", 30, 66, 140, 32, ROXO, function() abrir(atual) end)
end

-- área de arraste dentro do jogo
local function area(inicio, mexeu)
	local p = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Text = "", ZIndex = 10}, tela)
	arrastar(p, inicio, function(d) mexeu(d / escala.Scale) end)
end

local function nave()
	local n = obj(tela, 20, 100, 22, 16, CIANO, 5)
	local tiros, inimigos = {}, {}
	local pts, vidas, cd, spawn, chefe, prox = 0, 3, 0, 0, nil, 15
	local hud = label(tela)
	local bx, by
	area(function() bx, by = n.x, n.y end, function(d)
		n.x = math.clamp(bx + d.X, 0, 200)
		n.y = math.clamp(by + d.Y, 18, 204)
		mover(n)
	end)
	return function(dt)
		cd -= dt; spawn -= dt
		if cd <= 0 then
			cd = .22
			table.insert(tiros, obj(tela, n.x+22, n.y+6, 10, 4, AMARELO, 2))
		end
		if pts >= prox and not chefe then
			chefe = obj(tela, 360, 70, 50, 70, ROXO, 12)
			chefe.vida = 20 + prox
		end
		if spawn <= 0 then
			spawn = chefe and .9 or math.max(.35, 1 - pts*.01)
			local e = obj(tela, chefe and chefe.x or 360, chefe and chefe.y+26 or math.random(20, 200), 18, 18, ROSA, 9)
			e.v = 70 + math.min(pts*2, 130) + math.random(40)
			table.insert(inimigos, e)
		end
		for i = #tiros, 1, -1 do
			local t = tiros[i]
			t.x += 320*dt; mover(t)
			local acertou = false
			if chefe and bateu(t, chefe) then
				acertou = true
				chefe.vida -= 1
				if chefe.vida <= 0 then
					chefe.f:Destroy(); chefe = nil
					pts += 5; prox = pts + 15
				end
			end
			for j = #inimigos, 1, -1 do
				if not acertou and bateu(t, inimigos[j]) then
					acertou = true
					table.remove(inimigos, j).f:Destroy()
					pts += 1
				end
			end
			if acertou or t.x > 360 then table.remove(tiros, i).f:Destroy() end
		end
		for i = #inimigos, 1, -1 do
			local e = inimigos[i]
			e.x -= e.v*dt; mover(e)
			if bateu(e, n) or e.x < -18 then
				table.remove(inimigos, i).f:Destroy()
				vidas -= 1
			end
		end
		if chefe then
			chefe.x = math.max(290, chefe.x - 40*dt)
			chefe.y = 85 + math.sin(os.clock()*1.5)*65
			mover(chefe)
			if bateu(chefe, n) then vidas = 0 end
		end
		hud.Text = "❤ "..math.max(vidas, 0).."   Pontos: "..pts..(chefe and "   CHEFE: "..chefe.vida or "")
		if vidas <= 0 then fim("nave", pts) end
	end
end

local function corrida()
	box(tela, 0, 83, 360, 3, ROXO); box(tela, 0, 143, 360, 3, ROXO)
	local faixa, pts, spawn = 2, 0, 0
	local carro = obj(tela, 30, 103, 44, 24, CIANO, 8)
	local rivais = {}
	local hud = label(tela)
	for i, d in ipairs({-1, 1}) do
		local b = new("TextButton", {Position = UDim2.fromOffset(0, (i-1)*110), Size = UDim2.fromOffset(360, 110),
			BackgroundTransparency = 1, Text = "", ZIndex = 10}, tela)
		b.MouseButton1Down:Connect(function() faixa = math.clamp(faixa + d, 1, 3) end)
	end
	return function(dt)
		spawn -= dt
		carro.y += (43 + (faixa-1)*60 - carro.y) * math.min(1, dt*15)
		mover(carro)
		if spawn <= 0 then
			spawn = math.max(.55, 1.2 - pts*.015)
			table.insert(rivais, obj(tela, 360, 43 + math.random(0, 2)*60, 44, 24, ROSA, 8))
		end
		for i = #rivais, 1, -1 do
			local r = rivais[i]
			r.x -= math.min(420, 130 + pts*5)*dt; mover(r)
			if bateu(r, carro) then return fim("corrida", pts) end
			if r.x < -44 then table.remove(rivais, i).f:Destroy(); pts += 1 end
		end
		hud.Text = "Toque em cima/embaixo   Pontos: "..pts
	end
end

local function cobra()
	local function cel(x, y, cor) return box(tela, x*15+1, 22+y*15+1, 13, 13, cor, 4) end
	local corpo = {{x=5,y=6}, {x=4,y=6}, {x=3,y=6}}
	for _, s in ipairs(corpo) do s.f = cel(s.x, s.y, VERDE) end
	local dir, nova = {1,0}, {1,0}
	local pts, comidas, t, pedras = 0, 0, 0, {}
	local fx, fy, ouro
	local function ocupado(x, y)
		for _, lista in ipairs({corpo, pedras}) do
			for _, s in ipairs(lista) do
				if s.x == x and s.y == y then return true end
			end
		end
		return x == fx and y == fy
	end
	local function livre()
		local x, y
		repeat x, y = math.random(0, 23), math.random(0, 12) until not ocupado(x, y)
		return x, y
	end
	fx, fy = livre()
	local fruta = cel(fx, fy, ROSA)
	local hud = label(tela, "Deslize para virar")
	local base
	area(function() base = Vector3.zero end, function(d)
		local m = d - base
		if m.Magnitude < 18 then return end
		base = d
		local v = math.abs(m.X) > math.abs(m.Y) and {math.sign(m.X), 0} or {0, math.sign(m.Y)}
		if v[1] ~= -dir[1] or v[2] ~= -dir[2] then nova = v end
	end)
	return function(dt)
		t += dt
		if t < math.max(.08, .18 - pts*.002) then return end
		t = 0; dir = nova
		local x, y = (corpo[1].x + dir[1]) % 24, (corpo[1].y + dir[2]) % 13
		local comeu = x == fx and y == fy
		for i = 1, #corpo - (comeu and 0 or 1) do
			if corpo[i].x == x and corpo[i].y == y then return fim("cobra", pts) end
		end
		for _, p in ipairs(pedras) do
			if p.x == x and p.y == y then return fim("cobra", pts) end
		end
		table.insert(corpo, 1, {x = x, y = y, f = cel(x, y, VERDE)})
		if comeu then
			pts += ouro and 3 or 1
			comidas += 1
			if comidas % 4 == 0 then
				local px, py = livre()
				if math.abs(px-x) + math.abs(py-y) > 4 then
					table.insert(pedras, {x = px, y = py, f = cel(px, py, rgb(120,120,140))})
				end
			end
			fx, fy = livre()
			ouro = math.random() < .2
			fruta.Position = UDim2.fromOffset(fx*15+1, 23+fy*15)
			fruta.BackgroundColor3 = ouro and AMARELO or ROSA
		else
			table.remove(corpo).f:Destroy()
		end
		hud.Text = "Pontos: "..pts
	end
end

local function blocos()
	local raq = obj(tela, 150, 204, 60, 9, CIANO, 4)
	local muro, bolas = {}, {}
	local pts, vidas, fase = 0, 3, 0
	local hud = label(tela)
	local function bola(x, y)
		local b = obj(tela, x, y, 9, 9, BRANCO, 5)
		b.vx, b.vy = math.random() < .5 and -120 or 120, -140
		table.insert(bolas, b)
	end
	local function montar()
		fase += 1
		local cores = {ROSA, ROXO, CIANO, VERDE}
		for l = 0, 3 do
			for c = 0, 8 do
				local ouro = math.random() < .1
				local o = obj(tela, 6 + c*39, 24 + l*16, 36, 13, ouro and AMARELO or cores[l+1], 3)
				o.ouro = ouro
				table.insert(muro, o)
			end
		end
	end
	montar()
	bola(176, 190)
	local bx
	area(function() bx = raq.x end, function(d)
		raq.x = math.clamp(bx + d.X, 0, 300)
		mover(raq)
	end)
	return function(dt)
		local m = math.min(1.6, 1 + (fase-1)*.15)
		for i = #bolas, 1, -1 do
			local b = bolas[i]
			b.x += b.vx*m*dt; b.y += b.vy*m*dt
			if b.x <= 0 then b.vx = math.abs(b.vx) elseif b.x >= 351 then b.vx = -math.abs(b.vx) end
			if b.y <= 18 then b.vy = math.abs(b.vy) end
			if b.vy > 0 and bateu(b, raq) then
				b.vy = -math.abs(b.vy)
				b.vx = (b.x + 4 - (raq.x + 30))*6
			end
			for j = #muro, 1, -1 do
				local o = muro[j]
				if bateu(b, o) then
					b.vy = -b.vy
					if o.ouro then bola(o.x, o.y) end
					table.remove(muro, j).f:Destroy()
					pts += 1
					break
				end
			end
			mover(b)
			if b.y > 220 then table.remove(bolas, i).f:Destroy() end
		end
		if #muro == 0 then montar() end
		if #bolas == 0 then
			vidas -= 1
			if vidas <= 0 then return fim("blocos", pts) end
			bola(raq.x + 26, 190)
		end
		hud.Text = "❤ "..vidas.."   Fase "..fase.."   Pontos: "..pts
	end
end

local function heroi()
	local s = best.heroi or {moedas = 0, dano = 1, auto = 0, nivel = 1}
	best.heroi = s
	local hp, max, t = 0, 0, 0
	local info = label(tela, "", 8, 4, 344, 16)
	local vida = label(tela, "", 8, 22, 344, 14)
	box(tela, 80, 38, 200, 8, BG, 4)
	local cheia = box(tela, 80, 38, 200, 8, ROSA, 4)
	local mob, espada, ajuda
	local function custoE() return math.floor(10 * s.dano^1.5) end
	local function custoA() return math.floor(25 * (s.auto+1)^1.6) end
	local function mostrar()
		info.Text = "Nível "..s.nivel.."   💰 "..s.moedas
		vida.Text = "HP "..math.ceil(hp)
		cheia.Size = UDim2.fromOffset(200 * math.max(0, hp/max), 8)
		espada.Text = "⚔ Espada "..s.dano.."  ($"..custoE()..")"
		ajuda.Text = "🤖 Ajudante "..s.auto.."  ($"..custoA()..")"
	end
	local function monstro()
		local chefao = s.nivel % 10 == 0
		max = math.floor(8 * 1.15^(s.nivel-1)) * (chefao and 5 or 1)
		hp = max
		local tipos = {"👾", "👹", "🧟", "🦇", "🕷"}
		mob.Text = chefao and "🐲" or tipos[math.random(#tipos)]
	end
	local function bater(d)
		hp -= d
		if hp <= 0 then
			s.moedas += math.ceil(max/4) + 2
			s.nivel += 1
			salvar()
			monstro()
		end
		mostrar()
	end
	mob = botao(tela, "", 130, 54, 100, 100, ROXO, function() bater(s.dano) end)
	mob.TextSize = 48
	espada = botao(tela, "", 8, 170, 168, 40, BG, function()
		local c = custoE()
		if s.moedas >= c then s.moedas -= c; s.dano += 1; salvar(); mostrar() end
	end)
	ajuda = botao(tela, "", 184, 170, 168, 40, BG, function()
		local c = custoA()
		if s.moedas >= c then s.moedas -= c; s.auto += 1; salvar(); mostrar() end
	end)
	monstro()
	mostrar()
	return function(dt)
		t += dt
		if t >= 1 then
			t = 0
			if s.auto > 0 then bater(s.auto) end
		end
	end
end

function abrir(jogo)
	limpar()
	atual = jogo
	layout(true)
	atualizar = jogo()
end

function home()
	limpar()
	layout(false)
	label(tela, "🎮 ARCADE", 0, 8, 164, 18, 15)
	local lista = {
		{"🚀", "Nave Neon", nave, ROXO}, {"🏎", "Corrida", corrida, ROSA},
		{"🐍", "Cobrinha", cobra, VERDE}, {"🧱", "Blocos", blocos, CIANO},
		{"⚔", "Herói", heroi, AMARELO},
	}
	for i, j in ipairs(lista) do
		local x, y = 14 + ((i-1) % 2)*76, 32 + math.floor((i-1)/2)*74
		botao(tela, j[1], x, y, 60, 50, j[4], function() abrir(j[3]) end).TextSize = 26
		label(tela, j[2], x-6, y+52, 72, 14, 11)
	end
end

local conn
conn = RunService.RenderStepped:Connect(function(dt)
	if not gui.Parent then conn:Disconnect() return end
	barra.Text = "≡  "..os.date("%H:%M")
	if atualizar and phone.Visible then
		local ok, erro = pcall(atualizar, math.min(dt, .05))
		if not ok then warn(erro); atualizar = nil end
	end
end)

local menos = botao(phone, "–", 0, 4, 22, 20, DARK, function()
	phone.Visible = false
	mini.Visible = true
end)
menos.Position = UDim2.new(1, -56, 0, 4)
local fechar = botao(phone, "X", 0, 4, 22, 20, ROSA, function() gui:Destroy() end)
fechar.Position = UDim2.new(1, -30, 0, 4)

home()
