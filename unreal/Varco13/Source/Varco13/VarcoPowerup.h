#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoPowerup.generated.h"
UCLASS()
class VARCO13_API AVarcoPowerup : public AActor {
 GENERATED_BODY()
public:
 AVarcoPowerup();
 virtual void BeginPlay() override;
 virtual void Tick(float DeltaSeconds) override;
 UPROPERTY(EditAnywhere,BlueprintReadOnly) int32 Kind=0;
};
