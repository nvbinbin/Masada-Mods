# NIYEMasadaCore Lua SDK 1.x

在 Masada Playtest Build `27304004` 中，安装 UE4SS 4.0.0 并启用 [NIYE MasadaCore 1.1.0](../仓库清单.md) 后，每个 UE4SS Lua Mod 都能在自己的 `Scripts/main.lua` 使用全局表 `NIYEMasadaCore`。由前置提供接口，自己的 Mod 只需打包 Lua 脚本。把 [NIYEMasadaCore.d.lua](NIYEMasadaCore.d.lua) 加入 LuaLS 工作区即可获得接口和字段提示。该文件仅供编辑器使用。

## 读取我的舰船和当前选择

将下面的示例存为一个新 Mod 的 `Scripts/main.lua`。进入战局后，它会在 UE4SS 日志打印一次舰队数量和选中的舰船，然后停止轮询。

```lua
local core = NIYEMasadaCore
if type(core) ~= "table" or type(core.Open) ~= "function" then
    print("[示例] 请安装并启用 NIYEMasadaCore 1.x\n")
    return
end
local api, err = core.Open(1, "Fleet")
if not api then
    print("[示例] "..err.."\n")
    return
end
local Fleet = api.Fleet
local function inspectOnce()
    local ships = Fleet.GetMyShips()
    local selected = ships and Fleet.GetSelectedShips()
    if not selected then
        ExecuteInGameThreadWithDelay(1000, inspectOnce)
        return
    end
    print(("己方 %d 艘，选中 %d 艘\n"):format(#ships, #selected))
    for _, ship in ipairs(selected) do
        print(("#%d %s，位置 %.0f %.0f %.0f\n"):format(
            ship.id, ship.hull, ship.x, ship.y, ship.z))
    end
end
ExecuteInGameThreadWithDelay(1000, inspectOnce)
```

`GetMyShips()` 返回本地玩家所属的有效舰船。共享舰队按当前阵营计算。`GetSelectedShips()` 读取游戏的实际多选集合，只保留属于这支舰队的船。未选中时得到空数组，战局尚未就绪时得到 `nil, reason`。船的 `id` 是本局 UID，`hull` 是舰型 ID。数组顺序可能变化。

两个快捷函数各读一次游戏。高频更新或要求同一帧数据时，在游戏线程中一次性读取舰船、选择和索引。

```lua
local function inspectSelection(Fleet)
    local ctx, err = Fleet.GetContext()
    if not ctx then return nil, err end
    local frame, reason = Fleet.Read(ctx, 0)
    if not frame then return nil, reason end
    for _, uid in ipairs(frame.selected) do
        local ship = frame.byId[uid]
        if ship then print(("%s #%d\n"):format(ship.hull, ship.id)) end
    end
    return #frame.ships
end
```

## 接口约定

`Open(1)` 检查全部功能。`Open(1, "Fleet", "Cargo")` 仅要求所列功能。成功返回当前 Mod 的 API 表，`Version` 和 `Build` 分别是前置版本和游戏构建号字符串。失败返回 `nil, reason`。应在注册回调、创建控件或读取游戏前完成检查。游戏和 UE4SS 的兼容校验由前置负责。

| 功能域 | 用途与返回值 |
| --- | --- |
| `Fleet` | `Read(ctx)` 读取舰队，`Read(ctx, 0)` 附带选择。`FromMenu(ctx, menu)` 解析当前右键目标。`GetBounds(pawn, menu)` 返回菜单四边坐标。`Send(ctx, frame, op, ids, to, point)` 提交舰队命令。 |
| `Autonomy` | `Read(ctx)` 返回含油量、装甲、机库、目标的船表。接战对象单列在 `contacts`。`Send(ctx, frame, id, order)` 提交单船命令。 |
| `Industry` | `Read(ctx)` 返回舰队、小队、库存、装配、科技及生产队列。这里的 `ship.uid` 是舰船 UID，`ship.id` 是舰型 ID。用 `Member`、`Total`、`InRange` 检查成员、库存及运输距离。`Send(ctx, frame, action, cmd)` 处理工业、移物、暂停、取消和停靠选项。 |
| `Cargo` | `Read(hud, panel, previous)` 返回快照、原因、版本标记和按舰船 UID 索引的当帧按钮。轮询时可传上次标记，未变化返回 `nil, "unchanged", previous`。点击和拖放时省略标记，重新核对来源。`GetLayout` 与 `GetSideLayout` 读取布局，`Send(hud, cmd)` 提交转运或装配。 |
| `Station` | 在菜单创建回调里用 `GetMenuSource()` 区分 `roster` 和 `world`。用 `GetOrigin(gs, pawn, menu, roster)` 保存舰船 UID 或空间点，`GetBounds` 与 `Style` 适配原版菜单。`Prepare(gs, pawn, menu, origin)` 返回 `ready` 时，仍需检查原版停靠按钮并由原版处理点击。 |
| `Radar` | 1.1.0 起。在游戏线程中调用 `SetRetention(gameSeconds)`，为仍有信号的已识别舰船保留关系颜色与身份。传 0 清空并关闭。 |

前三个域各有 `GetContext()`。在游戏线程中按当前战局获取上下文，用同一域的上下文和快照调用后续接口。切换战局、重连、菜单关闭或 HUD 重建后丢弃旧引用。舰队和自律提供 `WatchOrders` 监听本地指令与联机回执，用法可参考[舰队任务和自律](../仓库清单.md)安装包中的 `Scripts/main.lua`。

命令提交成功只表示请求已发出。应等待后续快照确认，不能因尚未观察到结果而重复发送。工业命令参数错误会抛出异常，调用前需校验输入。生产队列按当前条目 ID 确认，可参考[小队工业](../仓库清单.md)安装包中的 `Scripts/scheduler.lua`。

## 按需启用雷达信息留存

需要此接口时在签名清单声明 `"RequiresCore": "1.1.0"`，入口先检查 `Open(1, "Radar")`。在游戏线程中调用一次 `api.Radar.SetRetention(600)` 即可保留最多 10 个游戏分钟。原版信号消失立即清除，未识别过的目标不会取得身份。单独加载 Core 或打开接口都不会启用留存。

参数使用非负整数游戏秒。成功返回 `true`，失败返回 `false` 和原因，`range` 表示参数超出范围，`hooks` 表示显示接口无法启用。设置作用于本机界面，每次设置都会清空先前记录。不要循环调用或让多个模块反复修改。该接口不提供不可见目标列表，也不改变选取和下令条件。

## 声明依赖

向[公共仓库投稿](../CONTRIBUTING.md)时，注明所需的 Core 最低版本。审核通过后，维护者会在签名清单中加入 `"RequiresCore": "1.0.0"`。管理器 1.5.5 起能在玩家确认后一起安装前置。这个例子要求 Core 1.x，最低为 1.0.0，且适配同一个游戏版本。

自行发布时，请在下载说明里写清前置版本和安装方式。`modinfo.json` 的普通依赖只提供提示。保留脚本入口的 `Open` 检查，以便在缺少前置或版本不匹配时安全退出。详见[管理器 Mod 作者指南](https://github.com/nvbinbin/Masada-Mod-Manager/blob/v1.5.5/docs/Mod作者指南.md)。
