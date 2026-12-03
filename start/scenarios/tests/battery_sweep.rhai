// Battery sweep: five rovers, five batteries, one drive. Runs when sweep.usda opens.
// To try other sizes, edit inputs:capacity in sweep.usda.
const ROVERS = ["A", "B", "C", "D", "E"];
const MIN_SOC = 0.20;
const MAX_TILT_DEG = 20.0;
const TIMEOUT_S = 1200.0;
const RATE = 8.0;

fn rover_path(n) { "/RimTraverse/Rover" + n }

fn simulation_dependencies(me, ctx) {
    let all = [];
    for n in ROVERS { all.push(find_path(rover_path(n))); }
    #{ modelica_entities: all, entity_reads: all, entity_writes: [],
       query_reads: ["QueryUsdPrim"], required_inputs: [] }
}

fn on_start(me, ctx) {
    this.t = 0.0; this.started = false; this.done = false; this.next_log = 60.0;
    this.runs = [];
    for n in ROVERS {
        let pack = query("QueryUsdPrim", #{ path: rover_path(n) + "/Battery", attrs: ["inputs:capacity"] });
        this.runs.push(#{ name: n, rover: find_path(rover_path(n)), route: find_path("/RimTraverse/Route" + n),
            ah: pack.attrs["inputs:capacity"], tilt: 0.0, soc: () });
    }
}

fn on_event(me, evt, ctx) {
    if evt.name != "route_completed" { return; }
    for i in 0..this.runs.len() {
        if this.runs[i].route == evt.source { this.runs[i].soc = get(this.runs[i].rover, "soc"); }
    }
}

fn on_tick(me, ctx) {
    if this.done { return; }
    this.t += dt();
    if !this.started && this.t >= 2.0 {
        this.started = true;
        emit("route_start");
        if !is_unattended() { set_rate(RATE); }
    }
    let arrived = 0;
    for i in 0..this.runs.len() {
        if this.runs[i].soc != () { arrived += 1; continue; }
        let tilt = tilt_deg(this.runs[i].rover);
        if this.t > 3.0 && tilt > this.runs[i].tilt { this.runs[i].tilt = tilt; }
    }
    if this.t >= this.next_log {
        this.next_log += 60.0;
        print("[sweep] t=" + round(this.t) + " s, " + arrived + " of " + this.runs.len() + " at the rim");
    }
    if arrived < this.runs.len() && this.t < TIMEOUT_S { return; }
    this.done = true;
    if !is_unattended() { set_rate(1.0); }
    let smallest = ();
    let all_arrived = [];
    for run in this.runs {
        all_arrived.push(t_true(run.soc != (), run.ah + " Ah never reached the rim"));
        let ok = run.soc != () && run.soc >= MIN_SOC && run.tilt <= MAX_TILT_DEG;
        if ok && (smallest == () || run.ah < smallest) { smallest = run.ah; }
        let left = if run.soc == () { "not arrived" } else { (round(run.soc * 1000.0) / 10.0) + "% left" };
        let line = run.ah + " Ah: " + left + ", max tilt " + (round(run.tilt * 10.0) / 10.0) + " deg: " + if ok { "PASS" } else { "FAIL" };
        print("[sweep] " + line);
        notify_kind(line, if ok { "success" } else { "error" });
    }
    let answer = if smallest == () { "no size passes R2 and R3" } else { "smallest passing battery: " + smallest + " Ah" };
    print("[sweep] RESULT " + answer);
    all_arrived.push(t_true(smallest != (), answer));
    report_verdict(all_arrived, "BATTERY SWEEP: " + answer, "BATTERY_SWEEP");
}
