using UnrealBuildTool;
public class Varco13Target : TargetRules {
 public Varco13Target(TargetInfo Target) : base(Target) {
 Type = TargetType.Game;
 DefaultBuildSettings = BuildSettingsVersion.V8;
 IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_9;
 ExtraModuleNames.Add("Varco13");
 }
}