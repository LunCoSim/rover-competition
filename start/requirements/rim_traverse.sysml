package RimTraverseRequirements {
    private import ScalarValues::Real;
    private import ScalarValues::String;

    attribute def SourceLocator :> String;
    part def EvidenceSource { attribute locator : SourceLocator; }
    part def RequirementEvidence {
        ref targetRequirement : SysML::RequirementUsage;
        ref part sources : EvidenceSource[0..*];
    }
    part missionBrief : EvidenceSource {
        attribute locator : SourceLocator = "twin:/BRIEF.md";
    }

    part def Rover;
    part rover : Rover;

    requirement def ReachTheRim {
        doc /* R1. The rover shall drive at least 500 m and arrive at the crater rim. */
        subject vehicle : Rover;
        attribute distanceM : Real;
        require constraint { distanceM >= 500.0 }
    }
    requirement def KeepEnergyInReserve {
        doc /* R2. The battery shall hold at least 20 percent of its charge on arrival. */
        subject vehicle : Rover;
        attribute arrivalCharge : Real;
        require constraint { arrivalCharge >= 0.20 }
    }
    requirement def StayUpright {
        doc /* R3. The rover body shall not tilt by more than 20 degrees during the drive. */
        subject vehicle : Rover;
        attribute maxTiltDeg : Real;
        require constraint { maxTiltDeg <= 20.0 }
    }
    requirement def PredictArrivalCharge {
        doc /* R4. At 250 m, the estimator shall predict the arrival charge within 5 percentage points. */
        subject vehicle : Rover;
        attribute predictionError : Real;
        require constraint { predictionError <= 0.05 }
    }

    requirement reachTheRim : ReachTheRim { subject vehicle : Rover; }
    requirement keepEnergyInReserve : KeepEnergyInReserve { subject vehicle : Rover; }
    requirement stayUpright : StayUpright { subject vehicle : Rover; }
    requirement predictArrivalCharge : PredictArrivalCharge { subject vehicle : Rover; }

    satisfy reachTheRim by rover;
    satisfy keepEnergyInReserve by rover;
    satisfy stayUpright by rover;
    satisfy predictArrivalCharge by rover;

    verification rimTraverse {
        subject vehicle : Rover;
        objective {
            verify reachTheRim;
            verify keepEnergyInReserve;
            verify stayUpright;
            verify predictArrivalCharge;
        }
    }

    part reachTheRimEvidence : RequirementEvidence {
        ref targetRequirement = reachTheRim;
        ref sources = (missionBrief);
    }
    part keepEnergyInReserveEvidence : RequirementEvidence {
        ref targetRequirement = keepEnergyInReserve;
        ref sources = (missionBrief);
    }
    part stayUprightEvidence : RequirementEvidence {
        ref targetRequirement = stayUpright;
        ref sources = (missionBrief);
    }
    part predictArrivalChargeEvidence : RequirementEvidence {
        ref targetRequirement = predictArrivalCharge;
        ref sources = (missionBrief);
    }
}
