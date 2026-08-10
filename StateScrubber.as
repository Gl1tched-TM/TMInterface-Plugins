// Documentation available at https://donadigo.com/tminterface/plugins/api
array<SimulationState@> stateScrub;
bool Pause;
bool RplyMd;
bool freeze;
int slider;
int statenumber;
bool finished;


void freezeVehicle(SimulationManager@ simManager) {
    auto@ const dyna = simManager.Dyna.RefStateCurrent;
    dyna.LinearSpeed = vec3(0);    
    dyna.AngularSpeed = vec3(0);
}


void OnRunStep(SimulationManager@ simManager) {

    //save states
    /*if (simManager.RaceTime >= 0 and !simManager.PlayerInfo.RaceFinished) {
        stateScrub.Add(simManager.SaveState());
        statenumber += 1;
    }
    if (simManager.RaceTime < 0) {
        statenumber = 0;
    }

    //stop if race is done
    if (simManager.PlayerInfo.RaceFinished) {
        finished = true;
    }
    */

    
    if (simManager.RaceTime >= 0 and stateScrub.Length > 0) {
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
    if (UI::Begin("State Scrubber")) {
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
    info.Version = "v1.0.0";
    info.Description = "Slide over any point of the race to rewind to it.";
    return info;
}
