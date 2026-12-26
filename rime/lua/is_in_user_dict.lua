-- is_in_user_dict.lua
-- 来源: https://github.com/iDvel/rime-ice/blob/main/lua/is_in_user_dict.lua
-- [LOCAL 修改] 由 moran.schema.yaml 注入（engine/filters/@before 0）。
--   本地配置 is_in_user_dict_indicator: "# " 作为标记（默认仍为 "* "）；
--   仅对词长 > 1 的候选加标记；判定依据 user_table / user_phrase（用户词库记录）。
--   改动明细见 LOCAL_CHANGES.md。

-- 根据是否在用户词典，在 comment 上加上一个星号 *
-- 在 engine/filters 增加 - lua_filter@*is_in_user_dict
-- 在方案里写配置项：
-- is_in_user_dict: true   为输入过的内容加星号
-- is_in_user_dict: false  为未输入过的内容加星号

local M = {}

function M.init(env)
    local config = env.engine.schema.config
    env.name_space = env.name_space:gsub('^*', '')
    M.is_in_user_dict = config:get_bool(env.name_space) or nil
    M.is_in_user_dict_indicator = config:get_string("is_in_user_dict_indicator") or "* "
end

local is_user = {
    user_table = true,
    user_phrase = true,
}

function M.func(input)
    for cand in input:iter() do
        if is_user[cand.type] == M.is_in_user_dict then
            -- ✅ 条件：词语长度 > 1（至少是双字词）[LOCAL 修改]
            local text_len = utf8.len(cand.text)
            if text_len > 1 then
                cand.comment = cand.comment .. M.is_in_user_dict_indicator
            end
        end
        yield(cand)
    end
end

return M