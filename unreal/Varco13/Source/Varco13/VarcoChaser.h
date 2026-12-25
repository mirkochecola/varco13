#pragma once
#include "CoreMinimal.h"
#include "VarcoInfected.h"
#include "VarcoChaser.generated.h"
UCLASS()
class VARCO13_API AVarcoChaser : public AVarcoInfected {
 GENERATED_BODY()
public:
 AVarcoChaser();
 virtual void Tick(float DeltaSeconds) override;
private:
 float AttackCooldown=0;
 float RetargetClock=0;
 float PathClock=0;
 TArray<FVector> Route;
 int32 RouteIndex=0;
 TWeakObjectPtr<class AVarcoOperator> CachedTarget;
};