-- 频道gglua8

-- 神仙旗下解密工具

-- BY X 接定制加解密工具 

-- 高效率 高运行 

-- 3141951907 @ qq.com
local dir = string.match(gg.getFile(), '(.-)/[^/]+$') or gg.EXT_CACHE_DIR

local function getPath() 
    return dir .. '/tmp.lua' 
end

Lasm = function (data)

gg.internal2(load(data),getPath())

data = io.open(getPath(),'r'):read("*a")

os.remove(getPath())

return data

end

local Y = function(func)
    return func(string.char, setmetatable, next, table.concat, string.sub, "__mod","__index", "__tostring", "__metatable", ".0")
end

function RandomStr(len)
    len=len or math.random(4,6)
    local str = ""
    str = string.char(math.random(65, 90))
    for num = 1, len - 1 do
        local number = math.random(1, 3)
        if number == 1 then
            str = str .. string.char(math.random(65, 90))
        elseif number == 2 then
            str = str .. string.char(math.random(97, 122))
        elseif number == 3 then
            str = str .. string.char(math.random(48, 57))
        end
    end
    return str
end

jmp_re = function(yx)
local s=0
local jmp={}
local my=986666
local Zl={
	["EQ"]="EQ ([01]) (%S+ %S+)",
	["LE"]="LE ([01]) (%S+ %S+)",
	["LT"]="LT ([01]) (%S+ %S+)",
	["TEST"]="TEST (v%d+) ([01])",
	["TESTSET"]="TESTSET (v%d+ v%d+) ([01])",
}
function logic(txt)
    local zl=txt:match("%S+")
    if Zl[zl] then
      txt=txt:gsub(Zl[zl],function (x,y)
        if tonumber(x)==0 then
            return zl.." 1 "..y
        elseif tonumber(x)==1 then
            return zl.." 0 "..y
        elseif tonumber(y)==0 then
            return zl.." "..x.." 1"
        elseif tonumber(y)==1 then
            return zl.." "..x.." 0"
        end
      end)
    end
    return txt
end
local function line(yx)
    return yx:gsub("\n%s+","\n")
end
function table_maxn(t)
    local mn = nil;
    for k, v in pairs(t) do
        if(mn == nil) then
            mn = v
        end
        if mn < v then
            mn = v
        end
    end
    return mn
end--table最大值
function jmp.hf(tab,cs)
	tab="\n\n\n\n"..tab.."\n\n\n"
	tab = tab:gsub("; .local v[^\n]+","")
	:gsub("; .end local v[^\n]+","")
	:gsub("%s*\n%s*","\n")
	:gsub("\n[A-Z]+ [^\n]+; garbage[^\n]*", "")
	:gsub("\n[A-Z]+ [^\n]+; unused[^\n]*", "")
	:gsub("%.line %d+","")
	:gsub(":goto_%d+\n[^\n]*; unused[^\n]*", "")
	:gsub("%s*\n%s*","\n")
	:gsub("(JMP[^\n]+)\nJMP","%1\nJMMP")
	tab=tab:gsub("(\n[TESLQ]+ [^\n]+\n)JMP([^\n]+\n)(:goto_%d+)","%1JMMP%2JMP %3 \n%3")
	:gsub("(\n[TESLQ]+ [^\n]+\n)JMP([^\n]+)(\n[^J])",function(x,y,z)
		my=my+1
		return x.."JMMP"..y.."\nJMP :goto_"..my.."\n:goto_"..my..z
	end)
	tab=tab:gsub("(\n[^J\n]+ [^\n]+\n)(:goto_%d+)","%1JMP %2\n%2")
	tab=tab:gsub("(\n:goto_%d+)","\nGOTO__%1").."\nGOTO__"
	local a={}
	local bpten
	for i,k,v in tab:gmatch("\n(:goto_)(%d+)(\n.-)%s+GOTO__") do--提取所有jmp
		a[tonumber(k)]=i..k..v
	end
	local w1 = tab:match("%S+")
	local c1,c2,c3,c4,c0={}
	if w1~=nil then
		if Zl[w1] then
			c0=tab:match("[^\n]+\n[^\n]+")
			c2=c0:match("JMMP :goto_(%d+)")
			if c2~=nil then
				c4=c0:gsub("JMMP :goto_","JMP :goto_")
				repeat
					if a[tonumber(c2)]==nil then
						break
					end
					c1[#c1+1]=a[tonumber(c2)]
					a[tonumber(c2)]=nil
					if c2~=nil then
						c3=c2
					end
					c2=c1[#c1]:match(".+JMP[^\n]+:goto_(%d+)")
					if c2==nil or not a[tonumber(c2)] then
						break
					end
				until c2==nil or not a[tonumber(c2)]
				for i,k in pairs(c1) do--删掉无用jmp
					if i~=#c1 then
						c1[i]=k:match("(.+)\n[^\n]+")
					elseif  i == #c1 and k:find("JMP[^\n]+:goto_999999") ~= nil then
						c1[i]=k:match("(.+)\n[^\n]+")
					end
				end
				c1=table.concat(c1,"\n")
			end
		end
	end
	local st=tab:match("JMP[^\n]+:goto_(%d+)")--勹配第一个jmp
	local b={}
	repeat--第一次逻辑恢复
		if a[tonumber(st)]==nil then
			break
		end
		b[#b+1]=a[tonumber(st)]
		a[tonumber(st)]=nil
		st=b[#b]:match(".+JMP[^\n]+:goto_(%d+)")
		if st==nil then
		    break
		end
		if not a[tonumber(st)] then
			break
		end
	until st==nil or not a[tonumber(st)]
	if not b[1] then
	    if cs then
	    	return "No"
	    else
	        print(b)
	        print(a)
	        os.exit()
	    end
	end
	b=table.concat(b,"\n")

	local sss=100000


	b=b:gsub("JMP[^\n]+:goto_(%d+)[^\n]*",function(x)--查找昨否有jmp残留
		if b:find("\n:goto_"..x.."\n")~=nil then
			return "JMP :goto_"..x
		end
		local lx=x
		local t={}
		repeat
			if not a[tonumber(x)] then
				break
			end
			t[#t+1]=a[tonumber(x)]
			a[tonumber(x)]=nil
			x=t[#t]:match(".+JMP[^\n]+:goto_(%d+)")
			if x==nil or not a[tonumber(x)] then
				break
			end
		until x==nil or not a[tonumber(x)]
		if not t[1] then
			return "JMP :goto_"..x
		end
		sss=sss+1
		return table.concat(t,"\n")
end)
xxx=os.clock()
::mlst::
	b=b:gsub("JMMP :goto_(%d+)[^\n]*",function(x)
		if b:find("\n:goto_"..x.."\n")~=nil then
			return "JMP :goto_"..x
		end
		local lx=x
		local t={}
		repeat
			if not a[tonumber(x)] then
				break
			end
			t[#t+1]=a[tonumber(x)]
			a[tonumber(x)]=nil
			x=t[#t]:match(".+JMP[^\n]+:goto_(%d+)")
			if x==nil or not a[tonumber(x)] then
				break
			end
		until x==nil or not a[tonumber(x)]
		if not t[1] then
			return "JMP :goto_"..x
		end
		sss=sss+1
		return table.concat(t,"\n")
end)

	if b:find("JMMP[^\n]*:goto_%d+") and a[tonumber(b:match("JMMP[^\n]*:goto_(%d+)"))] then--循环查找是否还有逻辑指令跳转分支
		goto mlst
	end
	
	for i,k in pairs({"FORLOOP","FORPREP"}) do--恢复数字for循环跳转位置
		b=b:gsub("(\n"..k.." v%d+ :goto_)(%d+)",function(n,x)
			if not a[tonumber(x)] then
				return n..x
			end
			local vv=a[tonumber(x)]
			a[tonumber(x)]=nil
			return n..vv:match(".+JMP[^\n]+:goto_(%d+)")
		end)
	end

	local fortl
	local forcs=0
	goto tfop
::tofcl::
	b=b:gsub("\n:goto_(%d+)(\nTFORCALL[^\n]+.-)(\nTFORLOOP v%d+ :goto_)("..fortl..")",function(e,n,o,x)--恢复泛型for循环逻辑
		if not a[tonumber(x)] then
			return "\n:goto_"..e..n..o..x
		end
		local t={}
		repeat
			if not a[tonumber(x)] then
				break
			end
			t[#t+1]=a[tonumber(x)]
			a[tonumber(x)]=nil
			x=t[#t]:match(".+JMP[^\n]+:goto_(%d+)")
			if x==nil or not a[tonumber(x)] then
				break
			end
		until x==nil or not a[tonumber(x)]
		if not t[1] then
			return "\n:goto_"..e..n..o..x
		end
		if a[tonumber(x)] then
			a[tonumber(x)]=a[tonumber(x)]:gsub("(\n:goto_"..i.."\n)","\nJMP :goto_"..e.."%1")
		else
			if not xmx then
				xmx = {}
			end
			xmx[fortl]=e
		end
		return "\n"..table.concat(t,"\n").."\n:goto_"..e..n..o..fortl
end)
	if xmx then
		for i,k in pairs(xmx) do
			b=b:gsub("(\n:goto_"..i.."\n)","\nJMP :goto_"..k.."%1")
		end
	end
	fortl=nil
	xmx=nil
::tfop::
forcs=forcs+1
if forcs>25 then
        if cs then
	    	return "No"
	    else
	        print(b)
	        print(a)
	        os.exit()
	    end
end
	for i in b:gmatch("TFORLOOP v%d+ :goto_(%d+)") do
		if b:find("\n:goto_"..i.."\n")==nil then
			fortl=i
			break
		end
	end
	if fortl then
		goto tofcl
	end
	if b:find("JMMP[^\n]*:goto_%d+") and a[tonumber(b:match("JMMP[^\n]*:goto_(%d+)"))] then--再次循环查找是否还有逻辑拀令跳转分支
		goto mlst
	end
	b=b:gsub("JMP[^\n]+:goto_(%d+)[^\n]*",function(x)--查找是否有jmp残留
		if b:find("\n:goto_"..x.."\n")~=nil then
			return "JMP :goto_"..x
		end
		local lx=x
		local t={}
		repeat
			if not a[tonumber(x)] then
				break
			end
			t[#t+1]=a[tonumber(x)]
			a[tonumber(x)]=nil
			x=t[#t]:match(".+JMP[^\n]+:goto_(%d+)")
			if x==nil or not a[tonumber(x)] then
				break
			end
		until x==nil or not a[tonumber(x)]
		if not t[1] then
			return "JMP :goto_"..x
		end
		sss=sss+1
		return table.concat(t,"\n")
    end)
	if type(c1)~="table" then
		b=c4.."\n"..b.."\n"..c1
	end
	b=b:gsub("\n%s+","\n")
	local css=0
	for i,k in pairs(a) do
		css=css+1
	end
	if css~=0 then
        if cs then
	    	return "No"
	    else
	        print(b)
	        print(a)
	        os.exit()
	    end
	end
	return b.."\nRETURN"
end

yx=yx:gsub("\n%s+","\n")

yx=yx:gsub("(([F %d]*); %d+ upvalues, %d+ locals, %d+ constants, %d+ funcs\n.source \"[^\n]+\"\n.linedefined %d+\n.lastlinedefined %d+\n.numparams %d+\n.is_vararg %d+\n.maxstacksize %d+)(.-)(\n%.[ef][nu][dn][c ][; ])",function(max,s,str,final)
	local start=""
	if s == "" then s="Main" end
if str:find("JMP :goto") then
	local mlgb = str
	local yx
	str=str:gsub("(.-)JMP[^\n]+:goto_",function(x)
		local vc,ck = x:match("(.+\n)([^\n]+\n)")
		if ck and vc then
			local zl=ck:match("%S+")
			if Zl[zl] then
				start = vc
				return ck.."JMP :goto_"
			else
				start = x
			end
		else
			start = x
		end
		return "JMP :goto_"
	end,1)
	if str:find("我真的服了") then
	    str,xxx=str:match("(.-)我真的服了(.+)")
	    final=xxx..final
	end
	str=jmp.hf(str,s)
	if str=="No" then
	    --[[print(max..mlgb..final)
	    os.exit()]]
	    local jg00 = max..mlgb..final
	    if button then
	        io.open(path2.."/"..s..".lua","w"):write(jg00)
	    end
		return jg00
	end
	
	local jg = max..start.."\n"..str..final
	local nr = jg
	jg = jg:gsub("JMP (:goto_%d+) [^\n]+",function(x)
	if not nr:find("\n"..x.."\n") then
	    return ""
	end
	end)
:gsub("JMP :goto_(%d+)[^\n]*\n:goto_(%d+)\n",function(x,y)
if x==y then
    return ":goto_"..y.."\n"
else
    return "JMP :goto_"..x.."\n:goto_"..y.."\n"
end
end)
local nr2 = jg
	jg = jg:gsub("\n(:goto_%d+)",function(x)
	if not nr2:find(" "..x.."%s") then
	    return ""
	end
	end)
	return jg
else
	return max..str..final
end
end)
yx=line(yx)
:gsub("JMP :goto_(%d+)[^\n]*\n:goto_(%d+)\n",function(x,y)
if x==y then
    return ":goto_"..y.."\n"
else
    return "JMP :goto_"..x.."\n:goto_"..y.."\n"
end
end)
return yx
end

o = gg.prompt({"请选择脚本"}, {gg.getFile()}, {"file"})

if not o then
    return print("未选择脚本")
end

local data = io.open(o[1],"r"):read("*a")

data=string.dump(load(data),true,true)

data = Lasm(data)

data=data:gsub("\n%s+","\n"):gsub("RETURN  ; garbage\n","")

data = data:gsub("Infinity.0", "1e3000")

data=string.dump(load(data),true,true)

data = Lasm(data)

data=data:gsub("\n%s+","\n"):gsub("RETURN  ; garbage\n","")

data = data:gsub("Infinity.0", "1e3000")
            :gsub("LOADBOOL v230 1\nLOADK v181 1\nLOADK v182 1\nLOADK v183 1", "")
            :gsub("TFORLOOP v229", "JMP")
            :gsub("FORPREP v181", "JMP")

data=string.dump(load(data),true,true)

data = Lasm(data)

data=data:gsub("\n%s+","\n"):gsub("RETURN  ; garbage\n","")

data = data:gsub("Infinity.0", "1e3000")

data=string.dump(load(data),true,true)

data = Lasm(data)

data=data:gsub("\n%s+","\n"):gsub("RETURN  ; garbage\n","")

data = data:gsub("Infinity.0", "1e3000")

data = jmp_re(data):gsub("LOADK v24%d+ 1e3000\nLOADK v24%d+ [^\n]+", "")

--[[LOADK v244 1e3000
LOADK v242 90468]]

data=data:gsub("\n%s+","\n"):gsub("RETURN  ; garbage\n","")

data = data:gsub("Infinity.0", "1e3000")

data=string.dump(load(data),true,true)

data = Lasm(data)

data=data:gsub("\n%s+","\n"):gsub("RETURN  ; garbage\n","")

data = data:gsub("Infinity.0", "1e3000")

data = data:gsub("LOADK v24%d+ 1e3000\nLOADK v24%d+ [^\n]+", "")

data=data:gsub("\n%s+","\n"):gsub("RETURN  ; garbage\n","")

data = data:gsub("Infinity.0", "1e3000")

data=string.dump(load(data),true,true)

data = Lasm(data)

data=data:gsub("\n%s+","\n"):gsub("RETURN  ; garbage\n","")

data = data:gsub("Infinity.0", "1e3000")

d = data

-- local a = load(d)(string.char, setmetatable, next, table.concat, string.sub, "__mod","__index", "__tostring", "__metatable", ".0")

v7 = d:gsub("(CALL v7..v9 v7..v7)", "%1\nRETURN v7..v7", 1)
v6 = d:gsub("(GETTABUP v6 u0 v6)", "%1\nRETURN v6..v6", 1)
v19 = d:gsub("(CALL v19..v21 v19..v19)", "%1\nRETURN v19..v19", 1)
v22 = d:gsub("(SETTABLE v24 v16 v25\nCALL v22..v24 v22..v22)", "%1\nRETURN v22..v22", 1)
v21 = d:gsub("(CALL v21..v23 v21..v21)", "%1\nRETURN v21..v21", 1)

local r = d:reverse()
r = r:gsub("72v 62v 52v ELBATTES", "52v..52v NRUTER\n72v 62v 52v ELBATTES", 1)
v25 = r:reverse()

-- v7 = io.open("out.lua","r"):read("*a")
-- v6 = io.open("out2.lua","r"):read("*a")
-- v19 = io.open("out3.lua","r"):read("*a")
-- v22 = io.open("out4.lua","r"):read("*a")
-- v21 = io.open("out5.lua","r"):read("*a")
-- v25 = io.open("out6.lua","r"):read("*a")

v7 = Y(load(v7))
v6 = Y(load(v6))
v19 = Y(load(v19))
v22 = Y(load(v22))
v21 = Y(load(v21))
v25 = Y(load(v25))

-- print(debug.getmetatable(v21))
-- print(v21[function() return {6900000} end])
-- print(v25)
-- print(v19 % 485921888)
-- print(v6(v7["OHNFIGKJJ"]))
-- print(v6(v7["LNI"]))

local Tab = {}
local Tab2 = {}

d = d:gsub("(.func (F%d+) ;[^\n]+\n.source [^\n]+\n.linedefined %d+\n.lastlinedefined %d+\n.numparams %d+\n.is_vararg %d+\n.maxstacksize %d+\n.upval %w+ nil ; %w+\n.upval %w+ nil ; %w+\n.upval %w+ nil ; %w+\nNEWTABLE v%d+ %d+ %d+\nGETUPVAL v%d+ u%d+\nGETUPVAL v%d+ u%d+\n.-\nSETLIST v0..v%d+ %d+\nRETURN v0..v0\nRETURN  ; unused\n.end ; F%d+)", function (A, F)
    -- print(F)
    local tab = {}
    A = A:gsub("GETUPVAL v%d+ u%d+\nGETTABUP v%d+ u%d+ ([^\n]+)\nCALL v%d+..v%d+ (v%d+)..v%d+", function (k, v)
        k = load("return "..k)()
        k = v6(v7[k])
        -- print(k)
        tab[#tab+1] = v19 % k
        return "LOADK " .. v.. ' ' .. k
       end)
    -- print(tab)
    Tab[F] = ('%q'):format(v22[function() return tab end]):gsub('\n', '\\n')
    -- print(A)
    return ''
end)
    :gsub("CLOSURE (v%d+) (F%d+)\nGETTABUP (v%d+) u%d+ (v%d+)", function (v, f, v2, v3)
        if v == v3 and Tab[f] then
            return 'LOADK ' .. v2 .. ' ' .. Tab[f]
        end
    end)
    :gsub("CLOSURE (v%d+) (F%d+)\nGETTABLE (v%d+) v%d+ (v%d+)", function (v, f, v2, v3)
        if v == v3 and Tab[f] then
            return 'LOADK ' .. v2 .. ' ' .. Tab[f]
        end
    end)
    :gsub("(.func (F%d+) ;[^\n]+\n.source [^\n]+\n.linedefined %d+\n.lastlinedefined %d+\n.numparams %d+\n.is_vararg %d+\n.maxstacksize %d+\n.upval %w+ nil ; %w+\n.upval %w+ nil ; %w+\nNEWTABLE v%d+ %d+ %d+\nGETUPVAL v%d+ u%d+\nGETTABUP v%d+ u%d+ [^\n]+\nCALL v%d+..v%d+ v%d+..v%d+\nSETLIST v0..v%d+ %d+\nRETURN v0..v0\nRETURN  ; unused\n.end ; F%d+)", function (A, F)
    A = A:gsub("GETUPVAL v%d+ u%d+\nGETTABUP v%d+ u%d+ ([^\n]+)\nCALL v%d+..v%d+ (v%d+)..v%d+", function (k, v)
        k = load("return "..k)()
        k = v6(v7[k])
        k = v21[function() return {k} end]
        Tab2[F] = k
        -- print(type(k))
        -- print(v21[function() return {k} end])
        -- print(k)
        return "LOADK " .. v.. ' ' .. k
       end)
    return ''
end)
    :gsub("CLOSURE (v%d+) (F%d+)\nGETTABUP (v%d+) u%d+ (v%d+)", function (v, f, v2, v3)
    if v == v3 and Tab2[f] then
        return "LOADK " .. v2 .. " " .. Tab2[f]
    end
end)
    :gsub("CLOSURE (v%d+) (F%d+)\nGETTABLE (v%d+) v%d+ (v%d+)", function (v, f, v2, v3)
    if v == v3 and Tab2[f] then
        return "LOADK " .. v2 .. ' ' .. Tab2[f]
    end
end)
    :gsub("LOADK (v%d+) (%d+)\nGETTABUP (v%d+) u%d+ (v%d+)", function (v, k, v2, v3)
    if v == v3 and v25[tonumber(k)] then
        return "LOADK " .. v2 .. ' ' .. v25[tonumber(k)]
    end
end)

--[[
for A, B in pairs(Tab) do
print(v22[B])
end
]]

-- print(Tab2)

io.open("dec.lua", "w"):write(d)

gg.alert("已输出到本目录 文件名为dec.lua")
--print(a)