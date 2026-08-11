// Documentation available at https://donadigo.com/tminterface/plugins/api
array<SimulationState@> stateScrub;
bool record;
int slider;
float RecordSpeed = 1;
int statenumber;


void freezeVehicle(SimulationManager@ simManager) {
    auto@ const dyna = simManager.Dyna.RefStateCurrent;
    dyna.LinearSpeed = vec3(0);    
    dyna.AngularSpeed = vec3(0);
}


void OnRunStep(SimulationManager@ simManager) {
    if (record and simManager.RaceTime >= 0 and !simManager.PlayerInfo.RaceFinished) {
        stateScrub.Add(simManager.SaveState());
    }
    if (simManager.PlayerInfo.RaceFinished) {
        record = false;
    }

    if (simManager.RaceTime >= 0 and stateScrub.Length > 0 and !record) {
        simManager.RewindToState(stateScrub[slider], false);
        freezeVehicle(simManager);
    }
}


void OnSimulationBegin(SimulationManager@ simManager, bool userCancelled) {
    stateScrub.Clear();
}


void OnSimulationEnd(SimulationManager@ simManager, SimulationResult) {
}

void OnSimulationStep(SimulationManager@ simManager, bool userCancelled) {
    if (simManager.RaceTime >= 0 and !simManager.PlayerInfo.RaceFinished) {
        stateScrub.Add(simManager.SaveState());
    }
}

void Main() {

}

void Render() {
    SimulationManager@ simManager = GetSimulationManager();
    if (UI::Begin("State Scrubber")) {
        if (UI::Button("Record")) {
            record = true;
            simManager.GiveUp();
            stateScrub.Clear();
            statenumber = 0;
            slider = 0;
            simManager.SetSpeed(RecordSpeed);

        }
        UI::PushItemWidth(110);
        RecordSpeed = UI::InputFloat("Record Speed", RecordSpeed, 1.0f);
        UI::PushItemWidth(190);
        slider = UI::SliderInt("##", slider, 0, stateScrub.Length);
    }
    UI::End();
}

void OnDisabled()
{
}

PluginInfo@ GetPluginInfo()
{
    auto info = PluginInfo();
    info.Name = "State Scrubber";
    info.Author = "Gl1tch3D";
    info.Version = "v1.2.0";
    info.Description = "Slide over any point of the race to rewind to it.";
    return info;
}
