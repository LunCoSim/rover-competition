within ;
model EnergyEstimator "Predicts the state of charge on arrival from the drive so far"
  parameter Real route_length_m = 520.0 "Planned length of the route";
  parameter Real min_distance_m = 20.0 "Drive this far before extrapolating";
  input Real soc(start = 1.0) "Battery state of charge, 0..1";
  input Real velocity_x "Rover velocity, m/s";
  input Real velocity_z "Rover velocity, m/s";
  output Real distance_m(start = 0.0, fixed = true) "Distance driven";
  output Real soc_per_m "Average charge used per metre";
  output Real predicted_soc "Expected state of charge at the rim";
equation
  der(distance_m) = sqrt(velocity_x^2 + velocity_z^2 + 1e-9);
  // TODO (R4): these two lines assume the rest of the drive costs nothing.
  soc_per_m = 0.0;
  predicted_soc = soc;
end EnergyEstimator;
