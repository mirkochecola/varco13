#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoMysteryBox.generated.h"
class UStaticMeshComponent;
UCLASS()
class VARCO13_API AVarcoMysteryBox:public AActor {
 GENERATED_BODY()
public:
 AVarcoMysteryBox();
 UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Mesh;
};