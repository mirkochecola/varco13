#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoGate.generated.h"
class AVarcoOperator;
class UStaticMeshComponent;
UCLASS()
class VARCO13_API AVarcoGate : public AActor {
 GENERATED_BODY()
public:
 AVarcoGate();
 UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Door;
 UPROPERTY(EditAnywhere,BlueprintReadWrite) int32 Price=750;
 UPROPERTY(BlueprintReadOnly) bool bOpen=false;
 UFUNCTION(BlueprintCallable) bool Purchase(AVarcoOperator* Buyer);
};