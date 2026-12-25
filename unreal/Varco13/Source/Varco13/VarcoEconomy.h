#pragma once
#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "VarcoEconomy.generated.h"
USTRUCT(BlueprintType)
struct FVarcoWeaponStats {
 GENERATED_BODY()
 UPROPERTY(BlueprintReadOnly) FString Name;
 UPROPERTY(BlueprintReadOnly) int32 Magazine=0;
 UPROPERTY(BlueprintReadOnly) float Damage=0;
 UPROPERTY(BlueprintReadOnly) float Interval=0;
 UPROPERTY(BlueprintReadOnly) float Reload=0;
};
UCLASS()
class VARCO13_API UVarcoEconomy:public UBlueprintFunctionLibrary {
 GENERATED_BODY()
public:
 UFUNCTION(BlueprintPure) static FVarcoWeaponStats Weapon(int32 Id);
 UFUNCTION(BlueprintPure) static int32 GatePrice(int32 Id);
 UFUNCTION(BlueprintCallable) static int32 RollMysteryBox();
 UFUNCTION(BlueprintPure) static int32 PerkPrice(int32 Id);
};