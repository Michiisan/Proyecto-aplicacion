-- Types.luau - Definiciones de tipos para type-checking y documentación
-- Usa Luau type annotations para mejor IDE support y detección de errores

-- ========== TIPOS BASE ==========
export type Vector3 = Vector3
export type Color3 = Color3
export type CFrame = CFrame
export type Instance = Instance
export type Player = Player
export type Model = Model
export type Part = Part
export type Humanoid = Humanoid
export type ProximityPrompt = ProximityPrompt
export type Tween = Tween
export type TweenInfo = TweenInfo
export type UDim2 = UDim2
export type Enum = Enum

-- ========== CONFIG TYPES ==========
export type SectorConfig = {
	name: string,
	startZ: number,
	endZ: number,
	side: number,
	color: Color3,
	requiredSpeed: number,
	policeSpeed: number,
	patrolSpeed: number,
	patrolCount: number,
	reward: number,
	index: number,
}

export type TrainingPadConfig = {
	x: number,
	z: number,
	color: Color3,
	name: string,
}

export type KioskConfig = {
	platformSize: Vector3,
	platformColor: Color3,
	platformMaterial: Enum.Material,
	-- ... resto de campos
}

export type PoliceConfig = {
	modelName: string,
	rootSize: Vector3,
	rootTransparency: number,
	bodyParts: { PoliceBodyPart },
	walkSpeedMultiplier: number,
	walkSwingSpeed: number,
	walkSwingAngle: number,
	arrivalThreshold: number,
	patrolXRange: { number },
	patrolZMargin: number,
	patrolWaitMin: number,
	patrolWaitMax: number,
	chaserSpawnOffsetX: number,
	chaserSpawnY: number,
	chaserSpawnZOffset: number,
	chaserZSpacing: number,
	catchDistance: number,
	chaseUpdateInterval: number,
}

export type PoliceBodyPart = {
	name: string,
	size: Vector3,
	offset: Vector3,
	color: Color3,
	material: Enum.Material?,
	role: string?,
}

export type LootConfig = {
	visualSize: Vector3,
	visualMaterial: Enum.Material,
	visualOffset: CFrame,
	attributes: {
		carrying: string,
		value: string,
		policeActive: string,
		training: string,
		progress: string,
	},
}

export type PlayerConfig = {
	leaderstats: {
		speed: { name: string, default: number },
		level: { name: string, default: number },
		money: { name: string, default: number },
	},
	spawnDelay: number,
	walkSpeedSync: boolean,
}

export type BillboardConfig = {
	size: UDim2,
	alwaysOnTop: boolean,
	labelBgColor: Color3,
	labelBgTransparency: number,
	labelTextScaled: boolean,
	labelFont: Enum.Font,
}

-- ========== ESTADO DEL JUEGO ==========
export type PlayerState = {
	player: Player,
	speed: number,
	level: number,
	money: number,
	isTraining: boolean,
	trainingProgress: number,
	carryingLoot: boolean,
	lootValue: number,
	policeActive: boolean,
	character: Model?,
	humanoid: Humanoid?,
	rootPart: Part?,
}

export type TrainingSession = {
	player: Player,
	pad: Part,
	connection: RBXScriptConnection?,
	isActive: boolean,
}

export type PoliceUnit = {
	model: Model,
	root: Part,
	type: "patrol" | "chaser",
	zone: SectorConfig?,
	target: Vector3?,
	isActive: boolean,
}

export type SectorState = {
	config: SectorConfig,
	kioskPosition: Vector3,
	kioskProduct: Part?,
	policeUnits: { PoliceUnit },
	patrolThreads: { thread },
	chaserThreads: { thread },
}

-- ========== EVENTOS ==========
export type GameEvents = {
	PlayerJoined: (player: Player) -> (),
	PlayerLeft: (player: Player) -> (),
	PlayerSpawned: (player: Player, character: Model) -> (),
	TrainingStarted: (player: Player, pad: Part) -> (),
	TrainingStopped: (player: Player) -> (),
	LevelUp: (player: Player, newLevel: number, newSpeed: number) -> (),
	LootStolen: (player: Player, sector: SectorConfig, value: number) -> (),
	LootDelivered: (player: Player, value: number) -> (),
	LootLost: (player: Player) -> (),
	PoliceChaseStarted: (player: Player, zone: SectorConfig) -> (),
	PoliceChaseEnded: (player: Player, caught: boolean) -> (),
}

-- ========== SISTEMAS (Interfaces) ==========
export type IWorldBuilder = {
	build: () -> (),
	cleanup: () -> (),
	createPart: (name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material, parent: Instance?) -> Part,
	createBillboard: (text: string, position: Vector3, color: Color3) -> Part,
}

export type IPlayerManager = {
	initialize: () -> (),
	setupPlayer: (player: Player) -> (),
	onCharacterAdded: (player: Player, character: Model) -> (),
	getPlayerState: (player: Player) -> PlayerState?,
	updatePlayerSpeed: (player: Player, speed: number) -> (),
	addMoney: (player: Player, amount: number) -> (),
}

export type ITrainingSystem = {
	initialize: () -> (),
	startTraining: (player: Player, pad: Part) -> (),
	stopTraining: (player: Player) -> (),
	updateProgress: (player: Player, deltaTime: number) -> (),
	checkLevelUp: (player: Player) -> boolean,
}

export type ISectorSystem = {
	initialize: () -> (),
	createSector: (config: SectorConfig) -> SectorState,
	getSectorAtPosition: (position: Vector3) -> SectorState?,
	getAllSectors: () -> { SectorState },
}

export type IPoliceSystem = {
	initialize: () -> (),
	createPoliceUnit: (position: Vector3, unitType: "patrol" | "chaser", zone: SectorConfig?) -> PoliceUnit,
	startPatrol: (unit: PoliceUnit, zone: SectorConfig) -> (),
	startChase: (unit: PoliceUnit, target: Player) -> (),
	updatePatrols: (deltaTime: number) -> (),
	updateChasers: (deltaTime: number) -> (),
	destroyUnit: (unit: PoliceUnit) -> (),
}

export type ILootSystem = {
	initialize: () -> (),
	stealLoot: (player: Player, sector: SectorConfig) -> boolean,
	deliverLoot: (player: Player) -> number,
	loseLoot: (player: Player) -> (),
	createVisual: (player: Player, color: Color3) -> Part?,
	destroyVisual: (player: Player) -> (),
}

-- ========== MÓDULOS EXPORTADOS ==========
export type ConfigModule = {
	General: typeof(Config.General),
	World: typeof(Config.World),
	Training: typeof(Config.Training),
	Sectors: { SectorConfig },
	Kiosk: typeof(Config.Kiosk),
	Police: typeof(Config.Police),
	Loot: typeof(Config.Loot),
	Player: typeof(Config.Player),
	Billboard: typeof(Config.Billboard),
}

return nil -- Solo tipos, no runtime