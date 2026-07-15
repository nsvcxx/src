-- GitHub: src/MechanicsModule.lua
-- Módulo focado puramente nas funções lógicas, matemáticas e físicas do sistema

local MechanicsModule = {}

-- Identifica qual membro focar de acordo com o padrão corporal do oponente
function MechanicsModule.obterMembroAlvo(character, membroSelecionado)
	if membroSelecionado == "CABECA" then
		return character:FindFirstChild("Head")
	elseif membroSelecionado == "TORSO" then
		-- Suporte híbrido para corpos antigos (R6) e modernos (R15)
		return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart")
	elseif membroSelecionado == "PERNAS" then
		return character:FindFirstChild("LeftLowerLeg") or character:FindFirstChild("Left Leg") or character:FindFirstChild("RightLowerLeg")
	end
	return character:FindFirstChild("Head")
end

-- Calcula e retorna a cor exata das 3 equipes diferentes para o ESP
function MechanicsModule.calcularCorTime(LocalPlayer, oponente, Teams)
	if not LocalPlayer.Team or not oponente.Team then 
		return Color3.fromRGB(255, 0, 0) -- Vermelho padrão se o mapa não tiver times oficiais
	end
	
	if oponente.Team == LocalPlayer.Team then 
		return Color3.fromRGB(0, 150, 255) -- Seus aliados serão sempre Azuis
	end
	
	local listaDeTimes = Teams:GetTeams()
	local indexRival = 1
	
	for _, timeObjeto in ipairs(listaDeTimes) do
		if timeObjeto ~= LocalPlayer.Team then
			if oponente.Team == timeObjeto then
				if indexRival == 1 then
					return Color3.fromRGB(255, 0, 50) -- Time Rival 2 = Vermelho
				elseif indexRival == 2 then
					return Color3.fromRGB(0, 255, 100) -- Time Rival 3 = Verde
				end
			end
			indexRival = indexRival + 1
		end
	end
	return Color3.fromRGB(255, 165, 0) -- Laranja se houver uma quarta equipe extra
end

-- Varre os jogadores do servidor e encontra o oponente vivo mais perto do cursor do mouse
function MechanicsModule.encontrarAlvoMaisProximo(LocalPlayer, Camera, UserInputService, config)
	local menorDistanciaCalculada = math.huge
	local pecaAlvoSelecionada = nil
	
	for _, player in pairs(game:GetService("Players"):GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local seMesmoTime = (player.Team == LocalPlayer.Team) and (LocalPlayer.Team ~= nil)
			if not seMesmoTime or config.focarAliados then
				local pecaMembro = MechanicsModule.obterMembroAlvo(player.Character, config.membroAlvo)
				local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
				
				if pecaMembro and humanoid and humanoid.Health > 0 then
					local screenPoint, noEcra = Camera:WorldToViewportPoint(pecaMembro.Position)
					if noEcra then
						local localizacaoMouse = UserInputService:GetMouseLocation()
						local distanciaCursor = (Vector3.new(screenPoint.X, screenPoint.Y, 0) - Vector3.new(localizacaoMouse.X, localizacaoMouse.Y, 0)).Magnitude
						
						if distanciaCursor < menorDistanciaCalculada and distanciaCursor < config.fovAimbot then
							menorDistanciaCalculada = distanciaCursor
							pecaAlvoSelecionada = pecaMembro
						end
					end
				end
			end
		end
	end
	return pecaAlvoSelecionada
end

return MechanicsModule
