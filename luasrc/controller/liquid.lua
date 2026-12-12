module("luci.controller.liquid", package.seeall)

function index()
	entry({"admin", "system", "liquid"}, nil, nil).dependent = false
	entry({"admin", "system", "liquid", "save_config"}, call("action_save_config")).leaf = true
end

function action_save_config()
	local http  = require "luci.http"
	local uci   = require "luci.model.uci".cursor()
	local fs    = require "nixio.fs"
	local jsonc = require "luci.jsonc"

	if not fs.stat("/etc/config/liquid") then
		fs.writefile("/etc/config/liquid", "config liquid 'main'\n")
	end

	local sec = uci:get("liquid", "main") and "main" or uci:get_first("liquid", "liquid")
	if not sec then
		uci:section("liquid", "liquid", "main", {})
		sec = "main"
	end

	local body = jsonc.parse(http.content() or "") or {}
	local keys = { "mode", "accent", "accent_custom", "bing", "glass_opacity" }
	for _, k in ipairs(keys) do
		local val = http.formvalue(k)
		if val == nil then
			val = body[k]
		end
		if val ~= nil then
			uci:set("liquid", sec, k, tostring(val))
		end
	end

	uci:commit("liquid")

	http.prepare_content("application/json")
	http.write_json({ ok = true })
end
