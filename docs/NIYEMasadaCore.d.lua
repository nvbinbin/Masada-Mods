---@meta
-- 仅供 LuaLS。不要复制进 Mod 的 Scripts 或在游戏内执行。
---@alias NIYEDomain "Fleet"|"Autonomy"|"Industry"|"Cargo"|"Station"|"Radar"

---@class NIYEPoint
---@field x number
---@field y number
---@field z number
---@field rock? integer

---@class NIYEContext
---@field key string 战局标识
---@field gs userdata
---@field gi userdata
---@field pc userdata
---@field world userdata
---@field pawn? userdata Fleet 专用
---@field remote? boolean Industry 专用

---@class NIYEFleetShip : NIYEPoint
---@field id integer 舰船 UID
---@field hull string 舰型 ID
---@field size integer
---@field pilot integer
---@field nav integer
---@field brain integer
---@field phase integer
---@field parent integer
---@field goal NIYEPoint
---@field role integer
---@field ore integer
---@field follow integer
---@field leader integer
---@field crewed boolean
---@field stance integer
---@field miner boolean 按实际装配识别
---@field length number
---@field class integer
---@field radius number

---@class NIYEPlayerFrame
---@field player integer
---@field faction string
---@field slot integer

---@class NIYEFleetFrame : NIYEPlayerFrame
---@field key string
---@field ships NIYEFleetShip[]
---@field byId table<integer,NIYEFleetShip>
---@field selected integer[] UID 列表，Read(ctx,0) 时填充
---@field point? NIYEPoint 菜单目标
---@field now number
---@field tick integer
---@field exit number

---@alias NIYEWatch fun(activeController: fun(): userdata?, observed: fun(id: integer, op: integer|string, target: integer?, point: userdata?), failed: fun(err: any), unbound: fun(name: string))
---@class NIYEFleet
---@field GetMyShips fun(): NIYEFleetShip[]?, string? 本地玩家的舰船
---@field GetSelectedShips fun(): NIYEFleetShip[]?, string? 当前选中的己方舰船
---@field GetContext fun(): NIYEContext?, string?
---@field Read fun(ctx: NIYEContext, kind?: integer, index?: integer): NIYEFleetFrame?, string?
---@field FromMenu fun(ctx: NIYEContext, menu: userdata): NIYEFleetFrame?, string?
---@field GetBounds fun(pawn: userdata, menu: userdata): number?, number?, number?, number?
---@field WatchOrders NIYEWatch
---@field Send fun(ctx: NIYEContext, frame: NIYEFleetFrame, op: integer|"launch", ids: integer[], to?: integer, point?: NIYEPoint): boolean, string?

---@class NIYEAutonomyShip : NIYEPoint
---@field id integer
---@field hull string
---@field ai boolean
---@field fuel number
---@field maxFuel number
---@field armor number
---@field maxArmor number
---@field shield number
---@field maxShield number
---@field hp number
---@field nav integer
---@field cruising boolean
---@field parent integer
---@field targets integer[]
---@field range number
---@field attacker integer

---@class NIYEAutonomyFrame : NIYEPlayerFrame
---@field key string
---@field tick integer
---@field time number
---@field ships NIYEAutonomyShip[]
---@field byId table<integer,NIYEAutonomyShip>
---@field contacts table<integer,NIYEPoint> 非己方的接战目标

---@class NIYEAutonomy
---@field GetContext fun(): NIYEContext?, string?
---@field Read fun(ctx: NIYEContext): NIYEAutonomyFrame?, string?
---@field WatchOrders NIYEWatch
---@field Send fun(ctx: NIYEContext, frame: NIYEAutonomyFrame, id: integer, order: table): boolean, string?

---@class NIYEIndustryShip : NIYEPoint
---@field uid integer 舰船 UID
---@field id string 舰型 ID
---@field name string
---@field items table[]
---@field queues table<integer,table[]>
---@field byEntry table<integer,table>
---@field range number
---@field docked boolean
---@field hp number
---@field fuel number
---@field ai boolean

---@class NIYEIndustryFrame : NIYEPlayerFrame
---@field session string
---@field time number
---@field simTick? integer
---@field ships NIYEIndustryShip[]
---@field byUid table<integer,NIYEIndustryShip>
---@field squads table[]
---@field bySquad table<integer,table>
---@field fittings table[]
---@field hulls table
---@field items table

---@class NIYEIndustry
---@field GetContext fun(): NIYEContext?, string?
---@field Read fun(ctx: NIYEContext): NIYEIndustryFrame?, string?, string?
---@field InRange fun(a: NIYEIndustryShip,b: NIYEIndustryShip): boolean
---@field Member fun(frame: NIYEIndustryFrame,group: integer,uid: integer): boolean
---@field Total fun(ship: NIYEIndustryShip,id: string,tech: integer,freeOnly?: boolean): integer
---@field Send fun(ctx: NIYEContext,frame: NIYEIndustryFrame,action: "inventory"|"industry"|"pause"|"cancel"|"dock",cmd: table): boolean
---@field SelectShip fun(hud: userdata,frame: NIYEIndustryFrame,uid: integer): boolean
---@field BindSquadRow fun()
---@field GetSquadRow fun(pane: userdata): integer

---@class NIYECargoShip
---@field id integer 舰船 UID
---@field hull string
---@field name string
---@field owned boolean
---@field available boolean
---@field home boolean
---@field items table[]

---@class NIYECargoFrame
---@field anchor integer
---@field selected integer
---@field focus integer
---@field home NIYECargoShip
---@field ships NIYECargoShip[]
---@field byId table<integer,NIYECargoShip>

---@class NIYECargo
---@field Read fun(hud: userdata,panel: userdata,previous?: table): NIYECargoFrame?, string?, table?, table<integer,userdata>?
---@field GetLayout fun(hud: userdata,flags: integer): table?
---@field GetSideLayout fun(hud: userdata,panel: userdata,grid: userdata): table?
---@field Send fun(hud: userdata,cmd: table): boolean

---@class NIYEStationOrigin
---@field shipUid? integer 船卡目标
---@field x? number 空间目标
---@field y? number
---@field z? number

---@class NIYEStation
---@field GetMenuSource fun(): string
---@field GetOrigin fun(gs: userdata,pawn: userdata,menu: userdata,roster: boolean): NIYEStationOrigin?
---@field GetBounds fun(gs: userdata,pawn: userdata,menu: userdata): number?, number?, number?, number?
---@field Style fun(gs: userdata,pawn: userdata,menu: userdata,index: integer,button: userdata): string
---@field Prepare fun(gs: userdata,pawn: userdata,menu: userdata,origin: NIYEStationOrigin): string

---@class NIYERadar
---@field SetRetention fun(gameSeconds: integer): boolean, string? 1.1.0 起。保留原版信号上已识别的身份，传 0 清空并停用

---@class NIYEApi
---@field Version string 前置版本
---@field Build string 游戏构建号
---@field Open fun(major: integer,...: NIYEDomain): NIYEApi?, string? 指定所需功能域，省略时检查全部
---@field Fleet NIYEFleet
---@field Autonomy NIYEAutonomy
---@field Industry NIYEIndustry
---@field Cargo NIYECargo
---@field Station NIYEStation
---@field Radar NIYERadar
NIYEMasadaCore = {}
