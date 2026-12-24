#pragma once
#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "VarcoRules.generated.h"

UCLASS()
class VARCO13_API UVarcoRules : public UBlueprintFunctionLibrary {
 GENERATED_BODY()
public:
 UFUNCTION(BlueprintPure, Category="Varco|Waves")
 static int32 WaveEnemyCount(int32 Wave, bool bCoop);
 UFUNCTION(BlueprintPure, Category="Varco|Waves")
 static int32 WaveBossCount(int32 Wave);
 UFUNCTION(BlueprintPure, Category="Varco|Waves")
 static float SpawnInterval(int32 Wave);
 UFUNCTION(BlueprintPure, Category="Varco|Score")
 static int32 KillPoints(bool bBoss, bool bHeadshot);
 UFUNCTION(BlueprintPure, Category="Varco|Waves")
 static int32 LootLimit(int32 Wave);
};