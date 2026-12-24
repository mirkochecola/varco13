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
};