#pragma once
#include "CoreMinimal.h"
#include "VarcoGameMode.h"
#include "VarcoBunkerMode.generated.h"
UCLASS()
class VARCO13_API AVarcoBunkerMode:public AVarcoGameMode{
 GENERATED_BODY()
public:
 AVarcoBunkerMode();
 virtual void BeginPlay() override;
};