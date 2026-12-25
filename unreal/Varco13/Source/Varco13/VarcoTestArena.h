#pragma once
#include "CoreMinimal.h"
#include "VarcoGameMode.h"
#include "VarcoTestArena.generated.h"
UCLASS()
class VARCO13_API AVarcoTestArena : public AVarcoGameMode {
 GENERATED_BODY()
public:
 virtual void BeginPlay() override;
};