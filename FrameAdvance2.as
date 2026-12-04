array<SimulationState@> states;

int framesToAdvance;

//sliders
int ticksback; 
int ticksforward;

int rewindIndex;
bool unloaded = false;

void ForceReloadCurrentList(){
    SetCurrentCommandList(GetCurrentCommandList());
}

void OnRunStep(SimulationManager@ simManager)
{
    if(simManager.RaceTime < 0) return;
    int currentIndex = simManager.RaceTime/10;

    if(int(states.Length) < currentIndex + 1){
        states.Resize(currentIndex + 1);
    }

    @states[currentIndex] = simManager.SaveState();

    if (framesToAdvance > 0) {
        framesToAdvance -= 1;
        if (framesToAdvance == 0) {
            simManager.SetSpeed(0);
        }
    }
}

void Reverse(int fromTime, int toTime, const string&in commandLine, const array<string>&in args) {
    SimulationManager@ simManager = GetSimulationManager();
    rewindIndex = simManager.RaceTime/10 - ticksback;
    if(int(states.Length) > rewindIndex){ // Check if we have enough states to rewind
        simManager.SetSpeed(0);
        simManager.RewindToState(states[rewindIndex], false);
        ForceReloadCurrentList();
    }

    TM::GameCamera@ camera = GetCurrentCamera();
                string cam;
                cam = camera.get_NameId();
    if (cam == "Behind") {
        ExecuteCommand("Cam 2;Cam 1", ExecuteCommandFlags::SuppressOutput);
    } else if (cam == "Close") {
        ExecuteCommand("Cam 1;Cam 2", ExecuteCommandFlags::SuppressOutput);
    }
}

void Advance(int fromTime, int toTime, const string&in commandLine, const array<string>&in args) {
    GetSimulationManager().SetSpeed(Math::Log10(ticksforward)*0.45+0.05);
    framesToAdvance = ticksforward;
}

void Render()
{   
    SimulationManager@ simManager = GetSimulationManager();
    if (UI::Begin("Frame Advance 2")) {    
        if(UI::BeginTable("FrameAdvanceTable", 2)){
            UI::TableNextRow();
            UI::TableSetColumnIndex(0);
            if (UI::Button("Forward ("+ticksforward+")",vec2(-1,25))) {
                GetSimulationManager().SetSpeed(Math::Log10(ticksforward)*0.45+0.05);
                framesToAdvance = ticksforward;
            }
            UI::TableSetColumnIndex(1);
            if (UI::Button("Backward ("+ticksback+")",vec2(-1,25)) && GetCurrentGameState() == TM::GameState::LocalRace) {
                TM::GameCamera@ camera = GetCurrentCamera();
                string cam;
                cam = camera.get_NameId();
                if (cam == "Behind") {
                    ExecuteCommand("Cam 2;Cam 1", ExecuteCommandFlags::SuppressOutput);
                } else if (cam == "Close") {
                    ExecuteCommand("Cam 1;Cam 2", ExecuteCommandFlags::SuppressOutput);
                }
                rewindIndex = simManager.RaceTime/10 - ticksback;
                if(int(states.Length) > rewindIndex){ // Check if we have enough states to rewind
                    simManager.SetSpeed(0);
                    simManager.RewindToState(states[rewindIndex], false);
                    ForceReloadCurrentList();
                }
            }
            UI::TableNextRow();
            UI::TableSetColumnIndex(0);
            UI::Text("Forward ticks");
            UI::TableSetColumnIndex(1);
            UI::Text("Backward ticks");
            UI::TableNextRow();
            UI::TableSetColumnIndex(0);
            UI::PushItemWidth(-1);
            ticksforward = UI::SliderIntVar("##MaxTicksForward", "timeforward", 1, 10);
            UI::TableSetColumnIndex(1);
            UI::PushItemWidth(-1);
            ticksback = UI::SliderIntVar("##MaxTicksBack", "timeback", 1, 10);
            UI::EndTable();
        } 
        UI::Text("Race Time: " + simManager.RaceTime);
    }  
    UI::End();

}

void Main()
{
    log("Plugin started.");
    RegisterVariable("timeback", 1);
    RegisterVariable("timeforward", 1);
    RegisterCustomCommand("reverse_frame", "Reverse back a frame, or multiple frames", Reverse);
    RegisterCustomCommand("advance_frame", "Advance a frame, or multiple frames", Advance);
}

void OnDisabled()
{
}

PluginInfo@ GetPluginInfo()
{
    auto info = PluginInfo();
    info.Name = "Frame Advance V2";
    info.Author = "Gl1tch3D & SkyCrafter";
    info.Version = "v3.1.0";
    info.Description = "Allows you to advance and rewind frames (Multiple if need be).";
    return info;
}
