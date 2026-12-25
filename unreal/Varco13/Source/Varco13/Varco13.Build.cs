using UnrealBuildTool;
public class Varco13 : ModuleRules {
 public Varco13(ReadOnlyTargetRules Target) : base(Target) {
 PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
 PublicDependencyModuleNames.AddRange(new string[] {"Core","CoreUObject","Engine","InputCore","NavigationSystem"});
 }
}