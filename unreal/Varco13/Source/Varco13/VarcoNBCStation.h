#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoNBCStation.generated.h"
class UStaticMeshComponent;
class AVarcoOperator;
UCLASS()
class VARCO13_API AVarcoNBCStation:public AActor{
 GENERATED_BODY()
public:
 AVarcoNBCStation();
 UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Mesh;
 bool Equip(AVarcoOperator* Player);
};