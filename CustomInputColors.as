// Documentation available at https://donadigo.com/tminterface/plugins/api
bool customColors = false;
const array<string> colorMode = { "[New!] Breathing" , "[New!] Color Gradient" , "Dual Colors", "Rainbow"};
string currentMode = "Select a Mode";


int colorSpeed = 2;
int breathingSlider = 0;
int breathingSpeed = 2;
int transparency = 255;
int inOut = 0;
int inOut2 = 1;

vec3 trackValue;
vec3 saveValue;
vec3 left;
vec3 right;
vec3 value1;
vec3 value2;
vec3 Color1;
vec3 Color2;
bool gradientColor = false;
bool fading = false;
bool rainbow = false;
bool breathing = false;
bool isSet = false;
bool loop = true;
CommandList colorChanger;

SimulationManager@ simManager = GetSimulationManager();



void changesteercolor() {
    
    float t = (simManager.GetInputState().Steer + 65536.0) / 131072.0;
    int currentSteer = simManager.GetInputState().Steer;
    bool kbright = simManager.GetInputState().Right;
    bool kbleft = simManager.GetInputState().Left;


    vec3 GradColor = vec3(
        
        lerp(right.x, left.x, t),
        lerp(right.y, left.y, t),
        lerp(right.z, left.z, t)
    );

    //Breathing
    if (currentMode == colorMode[0]) {
        rainbow = false;
        ExecuteCommand("steer_color " + Math::Abs(right.x) + "," + Math::Abs(right.y) + "," + Math::Abs(right.z) + "," + transparency, ExecuteCommandFlags::SuppressOutput);


    //Dual Colors
    } else if (currentMode == colorMode[2] and customColors) {
        rainbow = false;
        if (currentSteer > 0 or kbright and !kbleft) {
            ExecuteCommand("steer_color " + Math::Abs(right.x) + "," + Math::Abs(right.y) + "," + Math::Abs(right.z), ExecuteCommandFlags::SuppressOutput);
        } else if (currentSteer < 0 or kbleft and !kbright){
            ExecuteCommand("steer_color " + Math::Abs(left.x) + "," + Math::Abs(left.y) + "," + Math::Abs(left.z), ExecuteCommandFlags::SuppressOutput);
        }


    //
    } else if (currentMode == colorMode[3]) {
        ExecuteCommand("steer_color " + Math::Abs(right.x) + "," + Math::Abs(right.y) + "," + Math::Abs(right.z), ExecuteCommandFlags::SuppressOutput);

    } else if (currentMode == colorMode[1]) {
        ExecuteCommand("steer_color " + Math::Round(lerp(right.x, left.x, t)) + "," + Math::Round(lerp(right.y, left.y, t)) + "," + Math::Round(lerp(right.z, left.z, t)),ExecuteCommandFlags::SuppressOutput);
    } else {
        return;
    }

    colorChanger.Process();
}



//set 2 values
//get the difference between them

void update()
{
    left.x = Math::Min(left.x, 255.f);
    left.y = Math::Min(left.y, 255.f);
    left.z = Math::Min(left.z, 255.f);
    right.x = Math::Min(right.x, 255.f);
    right.y = Math::Min(right.y, 255.f);
    right.z = Math::Min(right.z, 255.f);

    value1.x = Math::Clamp(value1.x, 0.f, 255.f);
    value1.y = Math::Clamp(value1.y, 0.f, 255.f);
    value1.z = Math::Clamp(value1.z, 0.f, 255.f);
    value2.x = Math::Clamp(value2.x, 0.f, 255.f);
    value2.y = Math::Clamp(value2.y, 0.f, 255.f);
    value2.z = Math::Clamp(value2.z, 0.f, 255.f);
    
}

float lerp(float min, float max, float t)
{
    return min + (max - min) * t;
    
}



void OnRunStep(SimulationManager@ simManager)
{
}

void loopcolors()
{
    if (currentMode == colorMode[3]) { //rainbow
        loop = false;
        if (right.x >= 255 and right.y >= right.z) {
            right.y += colorSpeed;
            loop = false;
        } else if (right.x >= 255 and right.y < 1 and right.z >= 255 and loop) {
            loop = false;
            right.z -= colorSpeed;
        }

        if (right.y >= 255) {
            right.x -= colorSpeed;
        }
        if (right.x < 1 and right.y == 255) {
            right.z += colorSpeed;
        }

        if (right.z >= 255) {
            right.y -= colorSpeed;
        }

        if (right.x >= right.y and right.z >= 255) {
            right.x += colorSpeed;
        }

        if (right.x >= right.z and right.y < 1) {
            loop = true;
            right.z -= colorSpeed;
        }



    } else if (currentMode == colorMode[0]) { // breathing
        if (inOut != 1) { // if 0, decrease
            transparency -= breathingSpeed;
            
        }
        if (transparency >= 255 and inOut == 1) {
            inOut = 0;
        }

        if (inOut != 1 and transparency <= breathingSlider) {
            inOut = 1;
        }
        if (inOut == 1) {
            transparency += breathingSpeed;
        }

        
    } else if (currentMode == colorMode[1]) { //dual color fade
        
    }
    

    

    

    right.x = Math::Clamp(right.x, 0.f, 255.f);
    right.y = Math::Clamp(right.y, 0.f, 255.f);
    right.z = Math::Clamp(right.z, 0.f, 255.f);
}


void Render(SimulationManager@ simManager)
{
    update();
    changesteercolor();
    if (rainbow and customColors) {
        loopcolors();
    } else if (breathing and customColors) {
        loopcolors();
    } else if (fading and customColors) {
        loopcolors();
    }

    
}

void Window()
{
    customColors = UI::Checkbox("Active", customColors);
    if (!customColors)
        return;
    UI::PushItemWidth(200);
    if (UI::BeginCombo("Color Mode", currentMode))
    {
        for (uint i = 0; i < colorMode.Length; i++)
        {
            const string color = colorMode[i];
            if (UI::Selectable(color, color == currentMode)) {
                currentMode = color;
            }
            
        }

        UI::EndCombo();
    }

    if (currentMode == colorMode[0]) { //Breathing
        left = value1;
        right = value1;
        breathing = true;
        fading = true;
        gradientColor = false;
        breathingSlider = UI::SliderInt("(0 = 0% opacity, 128 = 50%)",breathingSlider,0,128);
        breathingSpeed = UI::SliderInt("Speed", breathingSpeed, 1, 10);
        UI::DragFloat3("##value", value1);
        if (UI::Button("Apply Color")) {
            left = value1;
            right = value1;
        }


    } else if (currentMode == colorMode[2]) { // Dual Colors
        left = value1;
        right = value2;
        isSet = false;
        rainbow = false;
        breathing = false;
        fading = true;
        gradientColor = false;
        UI::DragFloat3("left", value1);
        UI::DragFloat3("right", value2);
        if (UI::Button("Apply")) {
            left = value1;
            right = value2;
        }
        



    } else if (currentMode == colorMode[3]) { //Rainbow
        rainbow = true;
        breathing = true;
        fading = true;
        gradientColor = false;
        if (rainbow and !isSet) {
            isSet = true;
            right.x = 255;
            right.y = 0;
            right.z = 0;
        }
        colorSpeed = UI::SliderInt("Speed", colorSpeed, 2, 10);



    } else if (currentMode == colorMode[1]) { 

        // Color Gradient
        rainbow = false;
        breathing = false;
        fading = false;
        gradientColor = true;
        UI::DragFloat3("Color 1", value1);
        UI::DragFloat3("Color 2", value2);
        if (UI::Button("Apply")) {
            right = value1;
            left = value2;
        }
    }
}

void Main()
{

    RegisterSettingsPage("Custom Input Colors", Window);
}

PluginInfo@ GetPluginInfo()
{
    auto info = PluginInfo();
    info.Name = "Custom Colors";
    info.Author = "Gl1tch3D";
    info.Version = "v3.1.0";
    info.Description = "Adds Multi-Color to the Input Display.";
    return info;
}
