// Mistria Auto Water
//
// Keeps the soil under everything you've planted wet, the same way a rainy day does. Rain gives no skill
// points or essence, and neither does this. Trees, bushes and grass never need water in this game.

#macro AUTOWATER_VERSION "0.1.0"
#macro AUTOWATER_NAME "autowater"
// how many tiles of the farm are looked at each frame
#macro AUTOWATER_STEP 100

function autowater_rt() {
    if (global[$ "__autowater"] == undefined) {
        global.__autowater = {
            registered: false,
            cfg: undefined,
            grid: undefined,       // the field you're standing in
            at: 0,                 // where the look around it is
            tick: 0,
            night: false,          // tonight's watering is done
            handles: autowater_handles,        // for other mods: is watering taken care of?
        };
    }
    return global.__autowater;
}
function autowater_register_callbacks() {
    var _rt = autowater_rt();
    if (_rt.registered) { return; }
    _rt.registered = true;
    mmapi_on("game.title_entered", autowater_reset);
    mmapi_register(autowater_tick);
}
function autowater_reset(_ctx) {
    var _rt = autowater_rt();
    _rt.grid = undefined;
    _rt.at = 0;
    _rt.night = false;
}
// Settings live in mod_data/autowater/autowater.json
// only_at_bedtime: the soil stays dry during the day, so you can still water by hand for the skill points.
// Whatever is still dry when you go to bed is watered then.
function autowater_cfg() {
    var _rt = autowater_rt();
    if (_rt.cfg != undefined) { return _rt.cfg; }
    var _src = mmapi_config_read_valid(AUTOWATER_NAME, 1);
    _rt.cfg = { auto_water: mmapi_config_bool(_src, "auto_water", true), only_at_bedtime: mmapi_config_bool(_src, "only_at_bedtime", false) };
    mmapi_config_write(AUTOWATER_NAME, 1, _rt.cfg);
    return _rt.cfg;
}
function autowater_handles() { return autowater_cfg().auto_water && !autowater_cfg().only_at_bedtime; }

// A dry tile with a crop of yours on it. The villagers' fields look after themselves.
function autowater_thirsty(_grid, _ni) {
    var _o = _grid.node_object_id[_ni];
    return _o != undefined && _grid.node_terrain_kind[_ni] == TerrainKind.Ground && object_id_to_object_category(_o) == ObjectCategory.Crop
        && !has_flag(_grid.node_flags[_ni], TileFlag.NpcFarm) && can_water_node(_grid, _ni);
}
// Waters one tile and redraws it. Silent: no swing, no sound.
function autowater_tile(_grid, _x, _y) {
    if (!autowater_thirsty(_grid, _grid.node_index_for_cell(_x, _y))) { return; }
    water_chunk(_grid, _x, _y);
    _grid.update_tilemap_for_node(_x, _y);
}
// Your farm, the greenhouses, and the one field in the story where you plant something.
function autowater_is_field(_grid) { return _grid.location_id == LocationId.PriestessQuarters || LOCATIONS[_grid.location_id].farm; }

// The last word each night, before the game lets everything grow. Covers every field, wherever you are.
function autowater_everything() {
    var _l = [GRIDS[LocationId.Farm], GRIDS[LocationId.PriestessQuarters]];
    for (var _i = 0, _n = DYNAMIC_GRIDS.count(); _i < _n; _i++) { array_push(_l, DYNAMIC_GRIDS.get(_i)); }
    for (var _i = 0; _i < array_length(_l); _i++) {
        var _g = _l[_i];
        if (_g == undefined || !autowater_is_field(_g)) { continue; }
        for (var _y = 0; _y < _g.dims.y; _y += 2) {
            for (var _x = 0; _x < _g.dims.x; _x += 2) { if (autowater_thirsty(_g, _g.node_index_for_cell(_x, _y))) { water_chunk(_g, _x, _y); } }
        }
    }
}

function autowater_tick() {
    var _rt = autowater_rt();
    if (!instance_exists(Game) || ARI == undefined || !autowater_cfg().auto_water) { return; }
    if (ARI.end_of_day_status != undefined || ANCHOR.get_menu(Menu.Eod) != undefined) {
        _rt.grid = undefined;                                        // look at everything again in the morning
        if (!_rt.night && GRIDS != undefined) { _rt.night = true; autowater_everything(); }
        return;
    }
    _rt.night = false;
    if (autowater_cfg().only_at_bedtime || !instance_exists(obj_ari) || !is_world_room(room()) || TAXI.is_traveling() || MIST.is_running() || GRID == undefined) { _rt.grid = undefined; return; }
    if (!autowater_is_field(GRID)) { _rt.grid = undefined; return; }
    var _w = GRID.dims.x div 2, _all = _w * (GRID.dims.y div 2), _todo = min(_all, AUTOWATER_STEP);
    if (_rt.grid != GRID) { _rt.grid = GRID; _rt.at = 0; _todo = _all; }                // just arrived: everything at once
    repeat (_todo) {
        autowater_tile(GRID, (_rt.at % _w) * 2, (_rt.at div _w) * 2);
        _rt.at = (_rt.at + 1) % _all;
    }
    // what you've just planted shouldn't wait for its turn
    if (++_rt.tick % 4 != 0) { return; }
    var _ax = (obj_ari.x div 16) * 2, _ay = (obj_ari.y div 16) * 2;
    for (var _y = max(0, _ay - 6); _y <= min(GRID.dims.y - 2, _ay + 6); _y += 2) {
        for (var _x = max(0, _ax - 6); _x <= min(GRID.dims.x - 2, _ax + 6); _x += 2) { autowater_tile(GRID, _x, _y); }
    }
}

mmapi_mod_declare(AUTOWATER_NAME, AUTOWATER_VERSION);
autowater_register_callbacks();
