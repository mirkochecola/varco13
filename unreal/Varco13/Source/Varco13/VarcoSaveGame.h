#pragma once
#include "CoreMinimal.h"
#include "GameFramework/SaveGame.h"
#include "VarcoSaveGame.generated.h"
USTRUCT(BlueprintType)
struct FVarcoDepot {
 GENERATED_BODY()
 UPROPERTY(EditAnywhere,BlueprintReadWrite,SaveGame) int32 Wallet=0;
 UPROPERTY(EditAnywhere,BlueprintReadWrite,SaveGame) TArray<int32> Items;
};
UCLASS()
class VARCO13_API UVarcoSaveGame : public USaveGame {
 GENERATED_BODY()
public:
 UPROPERTY(EditAnywhere,BlueprintReadWrite,SaveGame) int32 BestWave=0;
 UPROPERTY(EditAnywhere,BlueprintReadWrite,SaveGame) int32 SuccessfulExtractions=0;
 UPROPERTY(EditAnywhere,BlueprintReadWrite,SaveGame) FVarcoDepot Alfa;
 UPROPERTY(EditAnywhere,BlueprintReadWrite,SaveGame) FVarcoDepot Bravo;
 UPROPERTY(EditAnywhere,BlueprintReadWrite,SaveGame) bool bBodycam=true;
};