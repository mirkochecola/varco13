#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoWallWeapon.generated.h"
class AVarcoOperator;
UCLASS()
class VARCO13_API AVarcoWallWeapon : public AActor {
 GENERATED_BODY()
public:
 AVarcoWallWeapon();
 UPROPERTY(EditAnywhere,BlueprintReadOnly) int32 WeaponId=0;
 UPROPERTY(EditAnywhere,BlueprintReadOnly) int32 Price=1500;
 bool Purchase(AVarcoOperator* Player);
};
