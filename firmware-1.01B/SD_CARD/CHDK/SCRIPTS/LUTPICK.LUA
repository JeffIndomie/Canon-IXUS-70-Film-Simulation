
-- @title LUT picker v3.6 (1.00C/1.01A/1.01B/1.02A)
-- @chdk_version 1.6.0
-- LUT Picker by Refty. Copyright (C) 2026 Refty.
-- SPDX-License-Identifier: GPL-2.0-only  (see LICENSE in the repository)
-- Native IXUS70 RAM colour-table selector. No flash writes.
-- Autostart reapplies last selection; manual run opens picker.
-- Successful autostart is silent and leaves ALT immediately.
-- Manual selection shows confirmation for 2 seconds before leaving ALT.
local DIR="A/CHDK/LUTS"
local DATA="A/CHDK/DATA/"
local bi=get_buildinfo()
if bi.platform~="ixus70_sd1000" or bi.platformid~=12623 then error("Wrong camera") end
-- CHDK build (platsub) -> Canon firmware versions it may run on
local fw_ok={ ["100c"]={ ["GM1.00C"]=true },
              ["101a"]={ ["GM1.01A"]=true, ["GM1.01B"]=true },
              ["101b"]={ ["GM1.01A"]=true, ["GM1.01B"]=true },
              ["102a"]={ ["GM1.02A"]=true } }
if not fw_ok[bi.platsub] then error("Wrong firmware build") end
if type(peek)~="function" or type(poke)~="function" then error("peek/poke unavailable") end
local version=""
for i=0,6 do version=version..string.char(peek(0xff818035+i,1)) end
if not fw_ok[bi.platsub][version] then error("Wrong Canon firmware") end
-- Canon code that must be exactly as expected before anything is changed.
-- 1.01A, 1.01B and 1.02A share the same addresses; 1.00C is shifted.
local checks_100c={
    {0xFF9CDBC0,0xE92D4070},{0xFF9CDBC4,0xE2400001},{0xFF9CDBC8,0xE24DD008},
    {0xFF9CDBCC,0xE1A06001},{0xFF9CDDB0,0xE3A02EB6},{0xFF9CDDB4,0xE1A01005},
    {0xFF9CDDB8,0xE59F001C},{0xFF9CDDBC,0xE2822004},{0xFF9CDDC0,0xEBFD298B},
    {0xFF9CDDD4,0x0000704C},{0xFF9CDDDC,0x00054D98},{0xFFA358C0,0xE92D4030},
    {0xFFA358C4,0xE59F5080},{0xFFA358C8,0xE3A04EB6},{0xFFA358CC,0xE24DD004},
    {0xFFA358E8,0xE5953000},{0xFFA358FC,0xE2822A02},{0xFFA35904,0xEB0052F3}
}
local checks_101_102={
    {0xFF9CDC34,0xE92D4070},{0xFF9CDC38,0xE2400001},{0xFF9CDC3C,0xE24DD008},
    {0xFF9CDC40,0xE1A06001},{0xFF9CDE24,0xE3A02EB6},{0xFF9CDE28,0xE1A01005},
    {0xFF9CDE2C,0xE59F001C},{0xFF9CDE30,0xE2822004},{0xFF9CDE34,0xEBFD296E},
    {0xFF9CDE48,0x0000704C},{0xFF9CDE50,0x00054D98},{0xFFA35934,0xE92D4030},
    {0xFFA35938,0xE59F5080},{0xFFA3593C,0xE3A04EB6},{0xFFA35940,0xE24DD004},
    {0xFFA3595C,0xE5953000},{0xFFA35970,0xE2822A02},{0xFFA35978,0xEB0052F3}
}
local checks=(bi.platsub=="100c") and checks_100c or checks_101_102
for _,v in ipairs(checks) do
    if peek(v[1],4)~=v[2] then error("Firmware code mismatch; no RAM changes made") end
end

local function readfile(path,limit)
    local f=io.open(path,"rb")
    if not f then return nil end
    local s=f:read(limit+1);f:close()
    if not s or #s>limit then return nil end
    return s
end
local function writefile(path,s)
    local f=io.open(path,"wb")
    if not f then return false end
    f:write(s);f:close()
    return readfile(path,#s)==s
end
local function adler(s)
    local a,b=1,0
    for i=1,#s do a=(a+s:byte(i))%65521;b=(b+a)%65521 end
    return b*65536+a
end
local function u32(s,i)
    local a,b,c,d=s:byte(i,i+3)
    return a+b*256+c*65536+d*16777216
end
local function native(s)
    if not s or #s~=2916 then return false end
    for i=4,2916,4 do if s:byte(i)>=64 then return false end end
    return true
end
local original=readfile(DATA.."IX70ORIG.BIN",2916)
if not native(original) or adler(original)~=1626829326 then error("Original table missing/invalid") end
local function allowed_name(name)
    return type(name)=="string" and #name<=100 and name:sub(1,1)~="." and
        not name:find("[/\\%z]") and name:lower():match("%.bin$")~=nil
end
local labels={
    ["ACROS.BIN"]="Acros",["ASTIA.BIN"]="Astia",
    ["PORTRA4P.BIN"]="Portra 400 Pastel",
    ["GOLD200.BIN"]="KODAK GOLD 200",
    ["CN400.BIN"]="Classic Negative 400",
    ["CN_SOFT.BIN"]="CLASSIC NEGATIVE SOFT",
    ["CLASCHRM.BIN"]="Classic Chrome",["CLASNEG.BIN"]="Classic Negative",
    ["ETERNA.BIN"]="Eterna",["ETERNABB.BIN"]="Eterna Bleach Bypass",
    ["PRONEG.BIN"]="Pro Neg Std",["PROVIA.BIN"]="Provia",
    ["REALAACE.BIN"]="Reala Ace",["VELVIA.BIN"]="Velvia"
}
local aliases={
    ["Classic_Negative.BIN"]="CLASNEG.BIN",
    ["Classic_Chrome.BIN"]="CLASCHRM.BIN",
    ["Eterna_Bleach_Bypass.BIN"]="ETERNABB.BIN",
    ["Pro_Neg_Std.BIN"]="PRONEG.BIN",["Reala_Ace.BIN"]="REALAACE.BIN"
}
-- Autostart: lean path. Re-applies the last look without scanning the LUT
-- folder or writing to the card. Same checks as apply() below.
if autostarted() then
    -- While loading, a shutter press must not stop the script (CHDK's default).
    -- In ALT mode the press is simply ignored; press again once the look is on.
    set_exit_key("no_key")
    local in_background=false        -- true once the buttons were handed back
    local function done(msg)
        if msg then print(msg) sleep(2500) cls() end
        if not in_background then exit_alt() end
    end
    local last=readfile(DATA.."LUTLAST.TXT",100) or "@ORIGINAL"
    last=aliases[last] or last
    if last=="@ORIGINAL" then done() return end                  -- nothing to apply
    if not allowed_name(last) then done("LUT autostart: bad LUTLAST.TXT") return end
    local target=readfile(DIR.."/"..last,2916)
    if not native(target) then done("Last LUT not found: "..last:sub(1,20)) return end
    -- Wait for still-photo shooting mode. Right after power-on this takes a
    -- moment. If the camera was started in playback (or is in video), hand the
    -- buttons back and keep waiting quietly in the background - no lens, no
    -- forced mode change - and apply the look as soon as you switch to
    -- shooting yourself.
    local t0=get_tick_count()
    local rec,video=get_mode()
    while (not rec) or video do
        if (not in_background) and get_tick_count()-t0>1500 then
            exit_alt()
            in_background=true
            -- buttons belong to the camera now, so the shutter can't cancel us;
            -- restore the normal stop key so ALT + shutter can still end the wait
            set_exit_key("shoot_full")
        end
        sleep(in_background and 250 or 50)
        rec,video=get_mode()
    end
    local function table_at(p)
        local chunks={}
        for i=0,2912,4 do
            local w=peek(p+i,4)
            local b0=w%256;w=(w-b0)/256
            local b1=w%256;w=(w-b1)/256
            local b2=w%256;w=(w-b2)/256
            chunks[#chunks+1]=string.char(b0,b1,b2,w%256)
        end
        return table.concat(chunks)
    end
    local live=readfile(DATA.."LUTLIVE.BIN",2916)
    local ix70=readfile(DATA.."IX70LUT.BIN",2916)
    local start=get_tick_count()
    while true do
        local p=peek(0x704c,4)
        if get_shooting() then
            start=get_tick_count()          -- never write the table while a photo is
                                            -- being focused/taken; wait for it to end
        elseif p and p>=0x1900 and p<=0x01fff49c and p%4==0 then
            local before=table_at(p)
            if before==target then done() return end              -- already active
            if (before==original or before==live or before==ix70) and peek(0x704c,4)==p then
                for i=1,2916,4 do poke(p+i-1,u32(target,i),4) end
                if table_at(p)~=target then
                    for i=1,2916,4 do poke(p+i-1,u32(before,i),4) end
                    done("LUT autostart: readback failed, restored") return
                end
                set_prop(184,0)
                done() return
            end
        end
        if get_tick_count()-start>3000 then                     -- table never became ready/known
            done("LUT autostart: colour table not ready") return
        end
        sleep(50)
    end
end

local function label(name)
    return labels[name:upper()] or name:sub(1,-5):gsub("_"," ")
end
local names=os.listdir(DIR) or {}
local looks={ {name="@ORIGINAL",label="Original Canon"} }
local valid={}
for _,name in ipairs(names) do
    if allowed_name(name) and not aliases[name] then
        local s=readfile(DIR.."/"..name,2916)
        if native(s) then valid[#valid+1]=name end
    end
end
table.sort(valid,function(a,b)return label(a):lower()<label(b):lower()end)
for _,name in ipairs(valid) do looks[#looks+1]={name=name,label=label(name)} end
local last=readfile(DATA.."LUTLAST.TXT",100) or "@ORIGINAL"
last=aliases[last] or last
local selected=1
for i,v in ipairs(looks) do if v.name==last then selected=i end end
local function ensure_still()
    local rec,video=get_mode()
    if video or get_shooting() then error("Use still-photo mode while idle") end
    if not rec then
        set_record(true)
        local start=get_tick_count()
        repeat
            sleep(50);rec,video=get_mode()
            if get_tick_count()-start>10000 then error("Switch to still shooting mode") end
        until rec
    end
end
local function current_table(p)
    local chunks={}
    for i=0,2912,4 do
        local w=peek(p+i,4)
        local b0=w%256;w=(w-b0)/256
        local b1=w%256;w=(w-b1)/256
        local b2=w%256;w=(w-b2)/256
        chunks[#chunks+1]=string.char(b0,b1,b2,w%256)
    end
    return table.concat(chunks)
end
local function apply(item,quiet)
    ensure_still()
    local target=original
    if item.name~="@ORIGINAL" then target=readfile(DIR.."/"..item.name,2916) end
    if not native(target) then error("LUT file missing/invalid") end
    local p=peek(0x704c,4)
    if not p or p<0x1900 or p>0x01fff49c or p%4~=0 then error("Colour table not ready; retry in still mode") end
    local before=current_table(p)
    local known=before==original or before==readfile(DATA.."IX70LUT.BIN",2916) or
        before==readfile(DATA.."LUTLIVE.BIN",2916)
    if not known then
        for _,v in ipairs(looks) do
            if v.name~="@ORIGINAL" and before==readfile(DIR.."/"..v.name,2916) then known=true;break end
        end
    end
    if not known then error("Unrecognised RAM table; restart camera") end
    if peek(0x704c,4)~=p then error("Colour table moved") end
    for i=1,2916,4 do poke(p+i-1,u32(target,i),4) end
    if current_table(p)~=target then
        for i=1,2916,4 do poke(p+i-1,u32(before,i),4) end
        error("Readback failed; previous table restored")
    end
    set_prop(184,0)
    local saved=writefile(DATA.."LUTLIVE.BIN",target)
    saved=writefile(DATA.."LUTLAST.TXT",item.name) and saved
    if quiet and saved then
        cls()
        exit_alt()
        return
    end
    cls();print("Loaded: "..item.label)
    if not saved then print("Could not remember selection") end
    print("Returning to shooting...")
    sleep(2000)
    cls()
    exit_alt()
end
set_console_layout(0,0,40,12)
local function draw()
    cls();print("LUT PICKER (experimental)")
    print("UP/DOWN choose  SET apply")
    print("MENU cancel")
    local first=math.max(1,selected-3)
    first=math.min(first,math.max(1,#looks-6))
    for i=first,math.min(#looks,first+6) do
        print((i==selected and "> " or "  ")..looks[i].label:sub(1,36))
    end
    print(selected.."/"..#looks)
end
draw()
while true do
    wait_click()
    if is_key("up") then selected=selected-1;if selected<1 then selected=#looks end;draw()
    elseif is_key("down") then selected=selected+1;if selected>#looks then selected=1 end;draw()
    elseif is_key("set") then apply(looks[selected]);return
    elseif is_key("menu") then cls();print("Selection unchanged");return end
end
