local options = ...
local useGlobalToken = options == nil
local environment = type(getgenv) == "function" and getgenv() or _G

if useGlobalToken then
 local token = environment.RELAY_PLAYER_TOKEN
  or environment.LJRPC_PLAYER_TOKEN
  or environment.LJRPC_LUA_TOKEN
 assert(type(token) == "string" and #token >= 32, "Set RELAY_PLAYER_TOKEN (or LJRPC_LUA_TOKEN) before running the loader")
 options = {
  Url = "wss://m4gix-ws.onrender.com/relay/ws",
  Token = token,
  ClientId = environment.LJRPC_CLIENT_ID,
  ScriptVersion = "2.2.0",
  AllowEval = true,
  WaitReady = true,
 }
else
 assert(type(options) == "table", "Pass LJRPC connection options to the loader")
 options = table.clone(options)
 options.Url = options.Url or "wss://m4gix-ws.onrender.com/relay/ws"
 if options.WaitReady == nil then options.WaitReady = true end
end

local source = options.Source
if not source and options.LocalPath then
 assert(type(readfile) == "function", "Local script access unavailable")
 source = readfile(options.LocalPath)
end
if not source then
 source = game:HttpGet(options.SourceUrl or "https://raw.githubusercontent.com/cagnastylepay-png/LJRPC/main/LJRPC.lua")
end

local chunk, reason = loadstring(source, "LJRPC")
assert(chunk, reason)
local rpc = chunk()
if useGlobalToken then
 rpc.Register("SmokePing", function() return "pong" end)
end

local session = rpc.Connect(options)
if useGlobalToken then
 print("[LJRPC] Connect� � Render � SmokePing disponible")
end
return session
