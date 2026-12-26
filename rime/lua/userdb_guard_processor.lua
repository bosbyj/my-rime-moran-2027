-- ===== [LOCAL] userdb_guard_processor.lua =====
-- 来源：本地新增（2026-12-03），由 moran.schema.yaml 的 __patch 注入
--       engine/processors/@before 2。
-- 作用：Ctrl+Delete 只对「用户词库里有记录的词」生效（候选注释带 # 的那些）：
--       删除即写 userdb 墓碑，用户词记录被去掉，# 标记随之消失。
--       词库里有、但用户词库没记录的候选按 Ctrl+Delete 会被吞键——那种情况没有可删的
--       记录，写墓碑只会让它在短码处失去加权后沉底（如「时」在 ui 上）。
-- 注：删掉用户词记录后该词回落码表权重；重打全码/短码上屏一次可重新入用户词库。
--
-- lua_processor 返回值：0=拒绝 1=接受(吞键) 2=放行
-- ==============================================

local kRejected = 0
local kAccepted = 1
local kNoop = 2

local XK_Delete = 0xffff

-- 与 is_in_user_dict.lua 的判定一致：这两类候选来自用户词库
local is_user = {
   user_table = true,
   user_phrase = true,
}

local M = {}

-- | 纯逻辑：候选是否带用户词库记录（即注释里会出现 # 的词）
function M.has_user_record(cand_type)
   return is_user[cand_type] == true
end

-- | 纯逻辑：按键是否是 Ctrl+Delete（与 express_editor 的 delete_candidate 绑定一致）
function M.is_ctrl_delete(key)
   return not key:release()
      and key.keycode == XK_Delete
      and key:ctrl()
      and not key:shift()
end

function M.func(key, env)
   if not M.is_ctrl_delete(key) then
      return kNoop
   end
   local context = env.engine.context
   if not context:has_menu() then
      return kNoop
   end
   local cand = context:get_selected_candidate()
   if not cand then
      return kNoop
   end
   local genuine = cand:get_genuine()
   if M.has_user_record(genuine.type) then
      return kNoop  -- 有用户词库记录，放行给 express_editor 写墓碑
   end
   return kAccepted  -- 无记录可删，吞键保护
end

return M
