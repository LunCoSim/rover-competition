// Mission check: starts the drive, watches it, and ends in one PASS or FAIL verdict.
// The limits repeat requirements/rim_traverse.sysml; change both together.
const MIN_SOC = 0.20;
const MAX_TILT_DEG = 20.0;
const MIN_DISTANCE_M = 500.0;
const MAX_PREDICTION_ERROR = 0.05;
const TIMEOUT_S = 1200.0;

fn simulation_dependencies(me, ctx) {
    let rover = find_path("/RimTraverse/Rover");
    let est = find_path("/RimTraverse/Estimator");
    #{ modelica_entities: [rover, est], entity_reads: [rover, est],
       entity_writes: [], query_reads: [], required_inputs: [] }
}

fn on_start(me, ctx) {
    this.rover = find_path("/RimTraverse/Rover");
    this.est = find_path("/RimTraverse/Estimator");
    this.t = 0.0; this.max_tilt = 0.0; this.half = (); this.done = false; this.next_log = 0.0;
    this.arrived = false; this.started = false;
}

fn on_event(me, evt, ctx) {
    if evt.name == "route_completed" { this.arrived = true; }
}

fn on_tick(me, ctx) {
    if this.done { return; }
    this.t += dt();
    if !this.started && this.t >= 2.0 { this.started = true; emit("route_start"); }
    let tilt = tilt_deg(this.rover);
    if this.t > 3.0 && tilt > this.max_tilt { this.max_tilt = tilt; }
    let d = get(this.est, "distance_m");
    let soc = get(this.rover, "soc");
    if this.half == () && d != () && d >= 250.0 { this.half = get(this.est, "predicted_soc"); }
    if this.t >= this.next_log {
        this.next_log += 60.0;
        print("[rim] t=" + round(this.t) + " s, " + round(d) + " m, battery " + round(soc * 100.0) + "%, tilt " + round(tilt) + " deg");
    }
    if !this.arrived && this.t < TIMEOUT_S { return; }
    this.done = true;
    let checks = [];
    checks.push(t_true(this.arrived && d >= MIN_DISTANCE_M, "R1 rim not reached: drove " + round(d) + " m"));
    checks.push(t_true(this.arrived && soc >= MIN_SOC, "R2 battery at " + round(soc * 1000.0) / 10.0 + "% at the end, needs 20%"));
    checks.push(t_true(this.max_tilt <= MAX_TILT_DEG, "R3 tilted to " + round(this.max_tilt * 10.0) / 10.0 + " deg, limit is 20"));
    let error = if this.half == () { 1.0 } else { (this.half - soc).abs() };
    checks.push(t_true(error <= MAX_PREDICTION_ERROR, "R4 estimator was off by " + round(error * 1000.0) / 10.0 + " points at 250 m, limit is 5"));
    print("[rim] END " + round(d) + " m in " + round(this.t) + " s, battery " + round(soc * 1000.0) / 10.0
        + "%, max tilt " + round(this.max_tilt * 10.0) / 10.0 + " deg, estimator error " + round(error * 1000.0) / 10.0 + " points");
    report_verdict(checks, "RIM TRAVERSE", "RIM_TRAVERSE");
}
