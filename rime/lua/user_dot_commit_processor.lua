-- ===== [LOCAL] user_dot_commit_processor.lua =====
-- 来源：本地/魔然（来源待核对上游）；由 moran.schema.yaml 的 __patch 注入
--       engine/processors/@before 1（user_dot_commit_processor 在 key_binder 之后、ascii_composer 之前）。
-- 作用：把 "." 键拦截：输入长度为 4 时模拟 "," 再 "1"（全码直出，即四码+逗号模式首选）；
--       其他长度模拟 "1"；依赖 speller/alphabet 与 delimiter 含 ","。
-- ==================================================
local kReject = 0
local kAccepted = 1
local kNoop = 2
local function user_dot_commit_processor(key_event, env)

  -- 检测句点键（keycode 0x2E）且未释放
  if key_event.keycode ~= 0x2E or key_event:release() then
    return kNoop
  end

  --   -- 检测逗号键（keycode 0x2C）且未释放
  -- if key_event.keycode ~= 0x2C or key_event:release() then
  --   return kNoop
  -- end

  local context = env.engine.context
  local input = context.input
  local composition = context.composition

  -- 检查是否在编辑状态（compose）
  if composition:empty() then
    return kNoop
  end

  -- 只在输入长度为 4 时触发
  if #input ~= 4 then
    -- 模拟按数字键1
    env.engine:process_key(KeyEvent("1"))
    return kAccepted
  end

  -- -- 模拟按斜杠键(/)
  -- 模拟按逗号
  env.engine:process_key(KeyEvent(","))
  -- 模拟按数字键1
  env.engine:process_key(KeyEvent("1"))
  -- 返回 kAccepted 阻止原始句点键的处理
  return kAccepted
end
return user_dot_commit_processor
