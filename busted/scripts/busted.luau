--!strict
-- Busted : mourir, être plaqué ou se rendre ne coûte pas pareil. Le jeu prend 0,75 % de BuckMe dans les trois cas
-- (1,25 % vus à 160 000 $). Au même instant, VISE met nos frais à la place de son montant (VISE::_FINE_SET), selon les étoiles : il prélève et affiche le bon.
-- Sans cela (VISE d'origine), on complète juste après : total juste, affichage faux. Le liquide, c'est le jeu qui le prend.
-- Les armes sont dans Lost Weapons. Rien pendant une mission.
local FRAIS = { -- { sans étoile, par étoile }
    mort = { 750, 750 }, -- frais d'hôpital
    plaque = { 0, 600 }, -- frais d'arrestation
    rendu = { 0, 300 }, -- s'est rendu : la moitié
}
local ETOILES_MAX = 5
local PART_MAX = 0.03 -- plus que ça de BuckMe d'un coup : ce n'est pas l'amende du jeu, on n'y touche pas
local ATTENTE = 30 -- secondes après le retour : au-delà, on oublie
local MEMOIRE = 3 -- secondes : le jeu efface les étoiles juste avant de prélever
local BANQUE = 0x545AA73A

if not vise.native.available() then
    return
end
local function log(m: string)
    vise.log("busted: " .. m)
end
local function appel(nom: any, sig: string, ...: any): any
    local ok, v = pcall(vise.native.call, nom, sig, ...)
    return if ok then v else nil
end
local function banque(delta: number): number?
    local n = appel("VISE::_ADD_CASH", "u32,i64->i64", BANQUE, delta)
    return if type(n) == "number" and n >= 0 then n else nil
end
local function poche(): number
    local n = appel("VISE::_ADD_CASH", "u32,i64->i64", 0x96F2DE61, 0)
    return if type(n) == "number" then n else 0
end
local function desarmer()
    appel("VISE::_FINE_SET", "i64,i64,i64,i32->i32", 0, 0, 0, 0)
end
local function mission(): boolean
    local ok, oui = pcall((vise :: any).story.is_mission_active)
    return not ok or oui ~= false -- dans le doute, on ne prend rien
end

local temps, etoiles, vues_a = 0, 0, -math.huge
local mission_avant, mission_depuis = false, 0
local compte = false -- déjà réglé : attendre que le joueur soit de nouveau debout et libre
local cas: any = nil -- { quoi, etoiles, solde, fin, perso }

local function frais(quoi: string, n: number): number
    local f = (FRAIS :: any)[quoi]
    return f[1] + f[2] * math.min(n, ETOILES_MAX)
end

vise.on_tick(function(dt: number)
    temps += dt
    local ped = appel("PLAYER::PLAYER_PED_ID", "->h")
    if type(ped) ~= "string" or #ped ~= 16 or ped == string.rep("\0", 16) then
        return
    end
    local mort = appel("ENTITY::IS_ENTITY_DEAD", "h->b", ped) == true
    local arrete = appel("PLAYER::IS_PLAYER_BEING_ARRESTED", "h,b->b", ped, false) == true
    if compte then
        compte = mort or arrete
        return
    end
    if not cas or mort or arrete then
        local n = appel("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", ped)
        if type(n) == "number" and (n >= etoiles or temps - vues_a > MEMOIRE) then
            etoiles, vues_a = n, temps
        end
    end
    -- La mort peut faire croire au jeu qu'une mission commence : seule compte une mission déjà en cours avant.
    if not cas and not mort and not arrete then
        local oui = mission()
        if oui ~= mission_avant then
            mission_avant, mission_depuis = oui, temps
        end
        return
    end
    if not cas then
        local solde = banque(0)
        if solde == nil then
            return
        end
        cas = { quoi = if mort then "mort" else "rendu", etoiles = etoiles, solde = solde, fin = temps + ATTENTE,
            perso = appel(0xE14D40F7F7B2B95D, "h->i32", ped), mission = mission_avant and temps - mission_depuis > 5 }
    end
    if mort or arrete then
        cas.fin = temps + ATTENTE
        cas.etoiles = math.max(cas.etoiles, etoiles)
        if mort then
            cas.quoi = "mort"
        elseif appel("TASK::IS_PED_CUFFED", "h->b", ped) == true then
            cas.quoi = "plaque" -- plaqué : menotté ; rendu de lui-même (R1) : jamais (relevé du 28/12)
        end
    end
    local solde = banque(0)
    if solde == nil then
        return
    end
    local du = math.min(frais(cas.quoi, cas.etoiles), math.max(cas.solde - 1, 0))
    -- Le jeu va prélever sa part : VISE met nos frais à la place du montant, et c'est ce montant que le jeu affiche.
    if solde == cas.solde and du > 0 and not cas.mission and cas.perso == appel(0xE14D40F7F7B2B95D, "h->i32", ped)
        and (cas.pose ~= du or temps - cas.pose_a > 10) then
        cas.pose, cas.pose_a = du, temps
        cas.arme = appel("VISE::_FINE_SET", "i64,i64,i64,i32->i32", du, solde, poche(), 20) == 1
    end
    local pris = cas.solde - solde
    if pris ~= 0 then
        local suite = string.format("%s, %d étoile(s) : le jeu a pris %d $ sur %d $", cas.quoi, cas.etoiles, pris, cas.solde)
        if cas.mission then
            log(suite .. " ; en mission, rien de plus")
        elseif cas.perso ~= appel(0xE14D40F7F7B2B95D, "h->i32", ped) then
            log(suite .. " ; autre personnage, rien de plus")
        elseif cas.arme and pris == du then
            log(string.format("%s, %d étoile(s) : frais %d $ prélevés par le jeu lui-même (au lieu de %s $), BuckMe : %d $", cas.quoi, cas.etoiles,
                du, tostring(appel("VISE::_FINE_TAKEN", "->i64")), solde))
        elseif pris < 0 or pris > cas.solde * PART_MAX + 1 then
            log(suite .. " ; ce n'est pas son amende, rien de plus")
        elseif du > pris then
            local reste = banque(-math.min(du - pris, math.max(solde - 1, 0)))
            log(string.format("%s, frais %d $, BuckMe : %s $", suite, du, tostring(reste)))
        elseif du < pris then
            local rendu = appel("VISE::_BANK_CREDIT", "i64->i64", pris - du)
            log(string.format("%s, frais %d $, rendu : %s $", suite, du, tostring(rendu)))
        end
        desarmer()
        cas, etoiles, compte = nil, 0, true
    elseif temps > cas.fin then
        log(cas.quoi .. " : le jeu n'a rien pris, nous non plus")
        desarmer()
        cas, etoiles, compte = nil, 0, true
    end
end)
if type(vise.on_unload) == "function" then
    vise.on_unload(function()
        desarmer()
    end)
end
-- Essais, appelés par 00_tests.luau.
vise.exports.provide("busted.essai_etoiles", function(): boolean
    local ped = appel("PLAYER::PLAYER_PED_ID", "->h")
    if type(ped) == "string" then
        appel("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", ped, 2)
        log("essai : 2 étoiles demandées")
    end
    return true
end)
vise.exports.provide("busted.essai_liquide", function(): boolean
    local n = appel("VISE::_ADD_CASH", "u32,i64->i64", 0x96F2DE61, 500)
    log("essai : 500 $ en liquide, poche : " .. tostring(n))
    return true
end)
log("prêt")
