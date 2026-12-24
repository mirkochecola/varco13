#pragma once
#include "CoreMinimal.h"
#include "GameFramework/HUD.h"
#include "VarcoHUD.generated.h"
UCLASS()
class VARCO13_API AVarcoHUD : public AHUD {
 GENERATED_BODY()
public: virtual void DrawHUD() override;
};