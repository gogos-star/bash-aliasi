local is_searching = false
local menu_active = false
local input_active = false
local input_text = ""
local sub_items = {}
local selected_idx = 1
local current_query = ""

local function clean_iptv_title(raw_title)
local t = raw_title
t = t:gsub("^[A-Za-z0-9]+%s*[-|:]%s*", "")
t = t:gsub("%[.-%]", "")
t = t:gsub("%([Hh][Dd]%)", ""):gsub("%([Ff][Hh][Dd]%)", ""):gsub("%(4[Kk]%)", ""):gsub("%(1080[Pp]%)", ""):gsub("%(720[Pp]%)", "")
t = t:gsub("([Ss]%d+)%s+([Ee]%d+)", "%1%2")
t = t:gsub("[/\\:*?\"<>|]", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
return t
end

local py_lines = {
    "import sys, os, json, re",
    "from babelfish import Language",
    "from subliminal import Video, list_subtitles, download_subtitles, region",
    "cache_dir = os.path.expanduser('~/.cache/subliminal')",
    "os.makedirs(cache_dir, exist_ok=True)",
    "region.configure('dogpile.cache.dbm', arguments={'filename': os.path.join(cache_dir, 'cachefile.dbm')})",
    "provider_configs = {}",
    "for p in ['~/.config/subliminal/subliminal.toml', '~/.config/subliminal.toml', '~/.subliminal.toml']:",
    "    toml_path = os.path.expanduser(p)",
    "    if os.path.exists(toml_path):",
    "        try:",
    "            try:",
    "                import tomllib",
    "            except ImportError:",
    "                import tomli as tomllib",
    "            with open(toml_path, 'rb') as f:",
    "                cfg = tomllib.load(f)",
    "                provider_configs = cfg.get('provider', {})",
    "            break",
    "        except Exception as e:",
    "            sys.stderr.write(f'Config error: {e}\\n')",
    "mode = sys.argv[1]",
    "query = sys.argv[2]",
    "video = Video.fromname(query + '.mkv')",
    "languages = {Language('srp'), Language('hrv')}",
    "active_providers = ['opensubtitlescom', 'podnapisi']",
    "subtitles_dict = list_subtitles([video], languages, providers=active_providers, provider_configs=provider_configs)",
    "subs = subtitles_dict.get(video, [])",
    "subs.sort(key=lambda s: (0 if str(s.language) == 'srp' else 1, getattr(s, 'provider_name', '')))",
    "if mode == 'list':",
    "    out = []",
    "    for idx, s in enumerate(subs):",
    "        lang = 'SR' if str(s.language) == 'srp' else 'HR'",
    "        prov_raw = getattr(s, 'provider_name', '')",
    "        prov = 'OpenSubtitles' if 'opensubtitles' in prov_raw else ('Podnapisi' if 'podnapisi' in prov_raw else prov_raw)",
    "        rel = getattr(s, 'release', None) or getattr(s, 'filename', None) or str(s.id)",
    "        out.append({'idx': idx, 'lang': lang, 'prov': prov, 'label': str(rel)})",
    "    print(json.dumps(out))",
    "elif mode == 'download':",
    "    chosen_idx = int(sys.argv[3])",
    "    chosen = subs[chosen_idx]",
    "    download_subtitles([chosen], providers=active_providers, provider_configs=provider_configs)",
    "    if chosen.content:",
    "        safe_name = re.sub(r'[^A-Za-z0-9_.-]', '_', query)[:40]",
    "        lang_tag = str(chosen.language)",
    "        prov_tag = getattr(chosen, 'provider_name', 'sub')",
    "        out_path = f'/tmp/mpv_{safe_name}_{lang_tag}_{prov_tag}_{chosen_idx}.srt'",
    "        with open(out_path, 'wb') as f:",
    "            f.write(chosen.content)",
    "        print(out_path)",
    "    else:",
    "        sys.stderr.write('Preuzimanje nije uspelo (proveri internet ili dnevni limit ako je OpenSubtitles).\\n')",
    "        sys.exit(2)"
}

local py_search_and_dl = table.concat(py_lines, "\n")

local function get_py_bin()
local py_bin = "python3"
local sub_file = io.open("/home/goran/.local/bin/subliminal", "r")
if sub_file then
    local first_line = sub_file:read("*l")
    sub_file:close()
    if first_line and first_line:match("^#!") then
        py_bin = first_line:gsub("^#!", ""):match("^%s*(.-)%s*$")
        end
        end
        return py_bin
        end
        local function close_menu()
        menu_active = false
        mp.remove_key_binding("sub_menu_up")
        mp.remove_key_binding("sub_menu_down")
        mp.remove_key_binding("sub_menu_enter")
        mp.remove_key_binding("sub_menu_esc")
        mp.remove_key_binding("sub_menu_edit")
        mp.osd_message("", 0)
        end

        local open_input_box

        local function render_menu()
        if not menu_active then return end
            local lines = {
                "Pretraga: '" .. current_query .. "'",
                "Strelica GORE/DOLE = izbor | ENTER = učitaj | E = izmeni naziv | ESC = izlaz",
                "-----------------------------------------------------------------------"
            }
            local start_i = math.max(1, selected_idx - 7)
            local end_i = math.min(#sub_items, start_i + 14)

            for i = start_i, end_i do
                local item = sub_items[i]
                local prefix = (i == selected_idx) and "▶ " or "   "
                table.insert(lines, string.format("%s[%s | %s] %s", prefix, item.lang, item.prov, item.label))
                end
                mp.osd_message(table.concat(lines, "\n"), 30)
                end

                local function download_chosen()
                local item = sub_items[selected_idx]
                close_menu()
                if not item then return end

                    is_searching = true
                    mp.osd_message("Skidam titl (" .. item.lang .. " - " .. item.prov .. ")...", 10)

                    mp.command_native_async({
                        name = "subprocess",
                        playback_only = false,
                        capture_stdout = true,
                        capture_stderr = true,
                        args = { get_py_bin(), "-c", py_search_and_dl, "download", current_query, tostring(item.idx) }
                    }, function(success, res, err)
                    is_searching = false
                    if success and res and res.status == 0 then
                        local srt_path = res.stdout:match("^%s*(.-)%s*$")
                        if srt_path ~= "" and mp.commandv("sub-add", srt_path) then
                            mp.osd_message("Učitan titl: [" .. item.lang .. " | " .. item.prov .. "] " .. item.label, 5)
                            end
                            else
                                local err_msg = (res and res.stderr and res.stderr ~= "") and res.stderr or tostring(err)
                                local last_line = err_msg:match("([^\r\n]+)[\r\n]*$") or err_msg
                                mp.osd_message("Download greška: " .. last_line, 8)
                                mp.msg.error("Subliminal download greška:\n" .. err_msg)
                                end
                                end)
                    end

                    local function open_menu()
                    menu_active = true
                    selected_idx = 1
                    mp.add_forced_key_binding("UP", "sub_menu_up", function()
                    selected_idx = (selected_idx > 1) and (selected_idx - 1) or #sub_items
                    render_menu()
                    end)
                    mp.add_forced_key_binding("DOWN", "sub_menu_down", function()
                    selected_idx = (selected_idx < #sub_items) and (selected_idx + 1) or 1
                    render_menu()
                    end)
                    mp.add_forced_key_binding("ENTER", "sub_menu_enter", download_chosen)
                    mp.add_forced_key_binding("e", "sub_menu_edit", function()
                    close_menu()
                    open_input_box(current_query)
                    end)
                    mp.add_forced_key_binding("ESC", "sub_menu_esc", close_menu)
                    render_menu()
                    end

                    local function run_search(query)
                    if is_searching then return end
                        current_query = query:match("^%s*(.-)%s*$")
                        if current_query == "" then
                            mp.osd_message("Prazan naziv za pretragu.", 3)
                            return
                            end

                            is_searching = true
                            mp.osd_message("Tražim SR/HR titlove (OpenSubtitles + Podnapisi) za: " .. current_query .. " ...", 15)

                            mp.command_native_async({
                                name = "subprocess",
                                playback_only = false,
                                capture_stdout = true,
                                capture_stderr = true,
                                args = { get_py_bin(), "-c", py_search_and_dl, "list", current_query }
                            }, function(success, res, err)
                            is_searching = false
                            if success and res and res.status == 0 then
                                local utils = require("mp.utils")
                                local parsed = utils.parse_json(res.stdout)
                                if parsed and #parsed > 0 then
                                    sub_items = parsed
                                    open_menu()
                                    else
                                        mp.osd_message("Nema SR/HR titlova za: '" .. current_query .. "'\nPritisni Shift+B da ručno ukucaš drugi naziv.", 6)
                                        end
                                        else
                                            local err_msg = (res and res.stderr) or tostring(err)
                                            local last_line = err_msg:match("([^\r\n]+)[\r\n]*$") or err_msg
                                            mp.osd_message("Greška: " .. last_line, 8)
                                            mp.msg.error("Subliminal greška:\n" .. err_msg)
                                            end
                                            end)
                            end

                            local function close_input_box()
                            input_active = false
                            mp.remove_key_binding("sub_input_any")
                            mp.remove_key_binding("sub_input_bs")
                            mp.remove_key_binding("sub_input_del_all")
                            mp.remove_key_binding("sub_input_enter")
                            mp.remove_key_binding("sub_input_esc")
                            mp.osd_message("", 0)
                            end

                            local function render_input_box()
                            if not input_active then return end
                                local msg = table.concat({
                                    "Ukucaj naziv filma/serije za pretragu (ENTER = traži | Ctrl+U = obriši sve | ESC = izlaz):",
                                                         "--------------------------------------------------------------------------------------",
                                                         "▶ " .. input_text .. "█"
                                }, "\n")
                                mp.osd_message(msg, 30)
                                end

                                open_input_box = function(initial_text)
                                if is_searching then return end
                                    if menu_active then close_menu() end
                                        input_active = true
                                        input_text = initial_text or ""

                                        mp.add_forced_key_binding("any_unicode", "sub_input_any", function(t)
                                        if t.event == "down" or t.event == "repeat" then
                                            if t.key_text and t.key_text ~= "" and t.key_text ~= "\r" and t.key_text ~= "\n" then
                                                input_text = input_text .. t.key_text
                                                render_input_box()
                                                end
                                                end
                                                end, { repeatable = true, complex = true })

                                        mp.add_forced_key_binding("BS", "sub_input_bs", function()
                                        input_text = input_text:gsub("[%z\1-\127\194-\244][\128-\191]*$", "")
                                        render_input_box()
                                        end, { repeatable = true })

                                        mp.add_forced_key_binding("Ctrl+u", "sub_input_del_all", function()
                                        input_text = ""
                                        render_input_box()
                                        end)

                                        mp.add_forced_key_binding("ENTER", "sub_input_enter", function()
                                        local q = input_text
                                        close_input_box()
                                        run_search(q)
                                        end)

                                        mp.add_forced_key_binding("ESC", "sub_input_esc", close_input_box)

                                        render_input_box()
                                        end

                                        mp.add_key_binding("b", "search_subs_auto", function()
                                        if menu_active then close_menu() return end
                                            local title = mp.get_property("media-title") or mp.get_property("filename/no-ext") or ""
                                            run_search(clean_iptv_title(title))
                                            end)

                                        mp.add_key_binding("B", "search_subs_manual", function()
                                        local title = mp.get_property("media-title") or mp.get_property("filename/no-ext") or ""
                                        open_input_box(clean_iptv_title(title))
                                        end)

                                        mp.add_key_binding("v", "toggle_sub", function()
                                        local vis = mp.get_property_bool("sub-visibility")
                                        mp.set_property_bool("sub-visibility", not vis)
                                        mp.osd_message("Titlovi: " .. (not vis and "UKLJUČENI" or "ISKLJUČENI"))
                                        end)
