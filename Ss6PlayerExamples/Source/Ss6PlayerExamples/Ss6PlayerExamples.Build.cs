// Copyright Epic Games, Inc. All Rights Reserved.

using UnrealBuildTool;

public class Ss6PlayerExamples : ModuleRules
{
	public Ss6PlayerExamples(ReadOnlyTargetRules Target) : base(Target)
	{
		PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;

		PublicDependencyModuleNames.AddRange(new string[] {
			"Core",
			"CoreUObject",
			"Engine",
			"InputCore",
		});

		PrivateDependencyModuleNames.AddRange(new string[] {
		});
	}
}
