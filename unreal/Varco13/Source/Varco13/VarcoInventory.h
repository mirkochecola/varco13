#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "VarcoInventory.generated.h"
USTRUCT(BlueprintType)
struct FVarcoItem {
 GENERATED_BODY()
 UPROPERTY(BlueprintReadOnly) int32 Id=0;
 UPROPERTY(BlueprintReadOnly) FIntPoint Position=FIntPoint::ZeroValue;
 UPROPERTY(BlueprintReadOnly) FIntPoint Size=FIntPoint(1,1);
};
UCLASS(ClassGroup=(Varco),meta=(BlueprintSpawnableComponent))
class VARCO13_API UVarcoInventory:public UActorComponent {
 GENERATED_BODY()
public:
 UPROPERTY(BlueprintReadOnly) TArray<FVarcoItem> Items;
 UPROPERTY(BlueprintReadOnly) TArray<FVarcoItem> Pockets;
 UFUNCTION(BlueprintCallable) bool TransferPocket(int32 Index,bool bToPocket);
 UFUNCTION(BlueprintPure) float CarriedWeight() const;
 UFUNCTION(BlueprintCallable) bool Pickup(int32 Id);
 UFUNCTION(BlueprintCallable) bool MoveItem(int32 Index,FIntPoint Position,bool Rotate);
 UFUNCTION(BlueprintCallable) bool RemoveItem(int32 Index);
private:
 bool Fits(FIntPoint P,FIntPoint S,int32 Ignore=INDEX_NONE) const;
};