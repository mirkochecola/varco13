#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoFusionStation.generated.h"
class AVarcoPowerSwitch;
class AVarcoOperator;
UCLASS()
class VARCO13_API AVarcoFusionStation : public AActor {
 GENERATED_BODY()
public:
 AVarcoFusionStation();
 UPROPERTY(EditAnywhere) TObjectPtr<AVarcoPowerSwitch> Power;
 bool Purchase(AVarcoOperator* Player);
};
