-- PLAY VOLTAGE! / BR008 / Local Studio library validation. No upload, no publication.
local Run=game:GetService("RunService")
assert(Run:IsStudio() and not Run:IsRunning(),"Use Studio Edit mode, not Play")
assert(game.GameId==0 and game.PlaceId==0,"Open an unpublished LOCAL place")
local SS=game:GetService("ServerStorage")
local Insert=game:GetService("InsertService")
local Content=game:GetService("ContentProvider")
local Http=game:GetService("HttpService")
assert(not SS:FindFirstChild("BR008_Imported") and not SS:FindFirstChild("BR008_LoadEvidence"),"Existing library: do not overwrite")
local specs=Http:JSONDecode([==[{"BR_ARC_001_R05_INTERIOR":{"id":"98817951637938","sha":"118f16b7085553a09f2c168c8c19d6eebcc74b5d6096d8a941bc88c8160fcb7f","count":40,"size":[34.431,23.68,19.875],"names":[]},"BR_ARC_002_INTERIOR_R04_LAYOUT":{"id":"136885695381767","sha":"0ea477165119910ef83b56e2c2e7d71b5ea0f6aa30bc8c99a694e16464dc5028","count":40,"size":[31.308001,24.450001,17.5],"names":[]},"BR_ENR_003":{"id":"92826687727231","sha":"3a767701be7a485f3765c6f44aa7650598f473475f8f681d8a8cfb942c7c6a1c","count":44,"size":[14.7,12.493213,14.7],"names":["body__cyan_glow_0","body__violet_glow_0","field_orbit_a_light__violet_glow_0","field_orbit_a_shell__navy_0","field_orbit_b_light__cyan_glow_0","field_orbit_b_shell__navy_0","floating_fragment_0__rock_light_0","floating_fragment_1__rock_0","floating_fragment_2__rock_light_0","floating_fragment_3__rock_0","floating_fragment_4__rock_light_0","fragment_mineral_0_facet0__crystal_violet_0","fragment_mineral_0_facet1__crystal_pink_0","fragment_mineral_0_facet2__crystal_deep_0","fragment_mineral_1_facet0__crystal_violet_0","fragment_mineral_1_facet1__crystal_pink_0","fragment_mineral_1_facet2__crystal_deep_0","fragment_mineral_2_facet0__crystal_violet_0","fragment_mineral_2_facet1__crystal_pink_0","fragment_mineral_2_facet2__crystal_deep_0","gravity_core_facet0__crystal_violet_0","gravity_core_facet1__crystal_pink_0","gravity_core_facet2__crystal_deep_0","projector_housing_0_violet_glow__violet_glow_0","projector_housing_1_violet_glow__violet_glow_0","projector_housing_2_violet_glow__violet_glow_0","projector_strip_0__amber_glow_0","projector_strip_1__amber_glow_0","projector_strip_2__amber_glow_0"]},"BR_ENR_004":{"id":"130158610712793","sha":"6d5f9d0bbaadacbff93815f0e935b6ea6a70fc0055dec5641b7003fdfd0d5651","count":31,"size":[5.527212,5.709527,4.672081],"names":["mineral_0_facet1__crystal_pink_0","mineral_1_facet1__crystal_pink_0","mineral_2_facet1__crystal_pink_0","mineral_3_facet1__crystal_light_0","mineral_4_facet1__crystal_pink_0","mineral_5_facet1__crystal_mint_0","mineral_6_facet1__crystal_mint_0","mineral_7_facet1__crystal_mint_0","mineral_8_facet1__crystal_mint_0","mineral_9_facet1__crystal_mint_0"]},"BR_ENR_005":{"id":"106596666395832","sha":"c3f560d5f4f0d0e8db19bd670e8cdfdad053f6d6f46e4cf703a799a41194f3cc","count":21,"size":[3.68,7.499308,3.68],"names":["beacon_core_facet0__crystal_cyan_0","beacon_core_facet1__crystal_light_0","beacon_core_facet2__crystal_dark_0","beacon_orbit_a_light__cyan_glow_0","beacon_orbit_a_shell__navy_0","beacon_orbit_b_light__amber_glow_0","beacon_orbit_b_shell__navy_0","body__cyan_glow_0","inset_light_0__blue_glow_0","inset_light_1__blue_glow_0","inset_light_2__blue_glow_0","inset_light_3__blue_glow_0"]},"BR_MON_001":{"id":"81911913558415","sha":"cc7fb382f9ac80390b7c5b06284e466b7a3c3dff6f3f99217655459b8fe76c28","count":24,"size":[21.4,12.543322,21.4],"names":["body__amber_glow_0","body__cyan_glow_0","fountain_core_facet0__crystal_cyan_0","fountain_core_facet1__crystal_light_0","fountain_core_facet2__crystal_dark_0","orbit_a_glow__cyan_glow_0","orbit_a_housing__navy_0","orbit_b_glow__amber_glow_0","orbit_b_housing__navy_0"]},"BR_MON_002":{"id":"99866863157264","sha":"2d88aa3cff0950fe477d8495b18b5fdcbc6e7b9c888b85ff31bc05e43fcbf04b","count":99,"size":[16.200001,39.238239,16.200001],"names":["body__amber_glow_0","body__cyan_glow_0","body__white_glow_0","collar_light_13__cyan_glow_0","collar_light_22.4__cyan_glow_0","collar_light_30.8__cyan_glow_0","collar_light_4.15__cyan_glow_0","fin_light_0_0__amber_glow_0","fin_light_0_1__amber_glow_0","fin_light_0_2__amber_glow_0","fin_light_2_0__amber_glow_0","fin_light_2_1__amber_glow_0","fin_light_2_2__amber_glow_0","fin_light_4_0__amber_glow_0","fin_light_4_1__amber_glow_0","fin_light_4_2__amber_glow_0","fin_light_6_0__amber_glow_0","fin_light_6_1__amber_glow_0","fin_light_6_2__amber_glow_0","fin_light_8_0__amber_glow_0","fin_light_8_2__amber_glow_0","inner_neon_lane_0_0__blue_glow_0","inner_neon_lane_0_1__blue_glow_0","inner_neon_lane_0_2__blue_glow_0","inner_neon_lane_1_0__blue_glow_0","inner_neon_lane_1_1__blue_glow_0","inner_neon_lane_1_2__blue_glow_0","inner_neon_lane_2_0__blue_glow_0","inner_neon_lane_2_1__blue_glow_0","inner_neon_lane_2_2__blue_glow_0","inner_neon_lane_3_0__blue_glow_0","inner_neon_lane_3_1__blue_glow_0","inner_neon_lane_3_2__blue_glow_0","inner_neon_lane_4_0__blue_glow_0","inner_neon_lane_4_1__blue_glow_0","inner_neon_lane_4_2__blue_glow_0","inner_neon_lane_5_0__blue_glow_0","inner_neon_lane_5_1__blue_glow_0","inner_neon_lane_5_2__blue_glow_0","inner_neon_lane_6_0__blue_glow_0","inner_neon_lane_6_2__blue_glow_0","inner_neon_lane_7_0__blue_glow_0","inner_neon_lane_7_2__blue_glow_0","inner_neon_lane_8_0__blue_glow_0","inner_neon_lane_8_2__blue_glow_0","inner_neon_lane_9_0__blue_glow_0","inner_neon_lane_9_1__blue_glow_0","inner_neon_lane_9_2__blue_glow_0","tower_badge_facet1__crystal_light_0","tower_core_facet0__crystal_cyan_0","tower_core_facet1__crystal_light_0","tower_core_facet2__crystal_dark_0","tower_orbit_a_light__cyan_glow_0","tower_orbit_a_shell__navy_0","tower_orbit_b_light__amber_glow_0","tower_orbit_b_shell__navy_0"]},"BR_PAV_001":{"id":"93886400072662","sha":"70894bb9c7505c4507c05c22a89ab67918686d848fe02d04f1429322946c565f","count":7,"size":[16.0,1.05,16.0],"names":[]},"BR_ROAD_001_BR008_R02":{"id":"90497047049690","sha":"faba44a3bf9d474a5c79fe23ae08f90a1007fcbe840249e4a2bc4ac49a457dda","count":12,"size":[80.0,1.126,48.0],"names":["cyan_glow_0"]},"BR_ROAD_002_BR008_R02":{"id":"127079321603482","sha":"e66c198d4c29b9ef031a045de1841a07530ff7b79eaf933572bff74ea178c673","count":10,"size":[44.0,1.026,32.0],"names":[]},"BR_ROAD_003_BR008_R02":{"id":"83429577632862","sha":"831b9f10fcb9a46a6e10dcf5972116579992a1b2c445df18b52243ac121d68fe","count":13,"size":[80.0,1.126,16.0],"names":["cyan_glow_0"]},"BR_SCI_009":{"id":"110033364163725","sha":"018618a4247948e1fcd1e3477b845e7c37801d58b08b24d251f757b55a7db7b3","count":11,"size":[13.6,11.56,4.6],"names":["body__cyan_glow_0","body__white_glow_0","gate_sign_accent__cyan_glow_0"]},"BR_URB_001":{"id":"128988795738950","sha":"809960a862d450a06a25d0410ffc7ee1f6ec85520dc471687db9ef11ea3a9e12","count":6,"size":[6.1,1.21,2.88],"names":["cyan_glow"]},"BR_URB_002":{"id":"133653650586721","sha":"fbf1cfe2303f088e6f59257528156d4668d8b3ec66efde8bb05407ad3e95ab83","count":7,"size":[6.4,3.19,2.641221],"names":["cyan_glow"]},"BR_URB_003":{"id":"93410946631353","sha":"81e0a3e07921d68d5cdeaf8a4701e03f02c1264963319002e06cf98fbe87538e","count":5,"size":[1.76,9.37,1.76],"names":["amber_glow","cyan_glow"]},"BR_VEG_001":{"id":"113911134014268","sha":"43efa05ea51e967d47ea4381273d5767e0e526e325dd59695523fe27fe73ab01","count":7,"size":[11.647851,13.295242,10.839011],"names":[]},"BR_VEG_002":{"id":"105466685330537","sha":"233f79450fe6f596d163fa85197aa11724495260eb33220cc0e61274647ebb16","count":7,"size":[10.436353,14.556186,10.42969],"names":[]},"BR_VEG_003":{"id":"89426707284082","sha":"00ee10207ad1477145a79bc498dd0e70e48afc1618377ca7bee8f77c5bb02b15","count":6,"size":[5.223545,1.001636,1.999288],"names":[]}}]==])
local allowed={Model=true,Folder=true,MeshPart=true,SurfaceAppearance=true,Texture=true,Decal=true,Attachment=true}
local function id(x)
    return tostring(x):match("^rbxassetid://(%d+)$") or tostring(x):match("[?&]id=(%d+)") or tostring(x):match("^%d+$")
end
local names={}
for k in pairs(specs) do table.insert(names,k) end
table.sort(names)
local folder=Instance.new("Folder");folder.Name="BR008_Imported"
local report={schema=1,owner="12185514645",scope="LOCAL_STUDIO_ONLY",models={},pbr_visual="NOT_RUN"}
local active=nil
local ok,why=pcall(function()
    for index,name in ipairs(names) do
        local s=specs[name]
        print(string.format("[BR008] %d/18 Loading %s",index,name))
        local m=Insert:LoadAsset(tonumber(s.id));active=m
        assert(m and m:IsA("Model"),"Model not loaded: "..name)
        -- LoadAsset can return a wrapper model; keep it intact, including all transforms.
        for _,o in ipairs(m:GetDescendants()) do
            assert(allowed[o.ClassName] and o.Archivable,"Unexpected class: "..name.."/"..o.ClassName)
        end
        local count,byName,meshSet,wanted,pbr=0,{},{},{},0
        local parts={}
        local function want(uri)
            if uri==nil or tostring(uri)=="" then return end
            local n=id(uri);assert(n and n~="0","Unrecognized asset reference: "..name.." / "..tostring(uri));wanted[n]=true
        end
        for _,o in ipairs(m:GetDescendants()) do
            if o:IsA("MeshPart") then
                count=count+1;byName[o.Name]=(byName[o.Name] or 0)+1
                local mid=id(o.MeshId);assert(mid and mid~="0","Missing MeshId: "..name.."/"..o.Name);meshSet[mid]=true
                want(o.MeshId);want(o.TextureID);table.insert(parts,o)
            elseif o:IsA("Decal") or o:IsA("Texture") then
                want(o.Texture);table.insert(parts,o)
            elseif o:IsA("SurfaceAppearance") then pbr=pbr+1 end
        end
        assert(count==s.count,"Mesh count mismatch: "..name.." expected "..s.count.." got "..count)
        for _,n in ipairs(s.names) do assert(byName[n]==1,"Required name missing/duplicated: "..name.."/"..n) end
        local _,size=m:GetBoundingBox()
        local expected=Vector3.new(s.size[1],s.size[2],s.size[3]);local delta=size-expected
        assert(math.abs(delta.X)<.25 and math.abs(delta.Y)<.25 and math.abs(delta.Z)<.25,"Scale/axis mismatch: "..name.." expected "..tostring(expected).." got "..tostring(size))
        local seen,failed={},{}
        for start=1,#parts,30 do
            local batch={};for j=start,math.min(start+29,#parts) do table.insert(batch,parts[j]) end
            Content:PreloadAsync(batch,function(uri,status)
                local n=id(uri)
                if status~=Enum.AssetFetchStatus.Success then table.insert(failed,tostring(uri).." "..tostring(status))
                elseif n then seen[n]=true end
            end)
        end
        assert(#failed==0,"Content failure: "..name.." "..table.concat(failed,"; "))
        for mid in pairs(wanted) do assert(seen[mid],"Content not confirmed: "..name.." / "..mid) end
        local ids={};for mid in pairs(meshSet) do table.insert(ids,mid) end;table.sort(ids)
        report.models[name]={asset_id=s.id,source_sha256=s.sha,mesh_count=count,mesh_ids=ids,size={size.X,size.Y,size.Z},pbr_count=pbr,status="LOCAL_LOAD_VERIFIED"}
        m.Name=name;m.Parent=folder;active=nil
        print(string.format("[BR008] PASS %d/18 %s | %d meshes",index,name,count))
    end
    assert(#folder:GetChildren()==18,"Incomplete library")
end)
if not ok then
    if active then active:Destroy() end;folder:Destroy();error("BR008_BLOCKED: "..tostring(why))
end
local evidence=Instance.new("StringValue");evidence.Name="BR008_LoadEvidence";evidence.Value=Http:JSONEncode(report)
folder.Parent=SS;evidence.Parent=SS
print("BR008_LIBRARY_OK 18/18 - Save LOCAL file as BR008_BIBLIOTECA_VALIDADA.rbxlx. PBR visual and runtime permissions pending.")
