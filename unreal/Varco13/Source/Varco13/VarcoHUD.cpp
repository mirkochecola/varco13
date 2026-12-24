#include "VarcoHUD.h"
#include "VarcoOperator.h"
#include "VarcoSurvival.h"
#include "VarcoWaveDirector.h"
#include "Engine/Canvas.h"
#include "EngineUtils.h"
void AVarcoHUD::DrawHUD(){
 Super::DrawHUD();
 auto* P=Cast<AVarcoOperator>(GetOwningPawn()); if(!Canvas || !P)return;
 float W=Canvas->ClipX,H=Canvas->ClipY;
 FLinearColor Cyan(.5f,.9f,.92f), White=FLinearColor::White;
 DrawRect(FLinearColor(0,0,0,.65f),16,H-110,220,94);
 DrawText(FString::Printf(TEXT("CIBO %d  INFEZIONE %d%%"),FMath::RoundToInt(P->Food),FMath::RoundToInt(P->Infection)),White,24,H-105);
 if(P->Survival&&P->Survival->bNBC)DrawText(TEXT("NBC ATTIVA"),Cyan,24,H-132);
 else if(P->Infection>=75)DrawText(TEXT("CONTAMINAZIONE CRITICA"),FLinearColor::Red,24,H-132);
 DrawText(FString::Printf(TEXT("SALUTE %d"),FMath::CeilToInt(P->Health)),White,24,H-84,nullptr,1.2f);
 DrawRect(FLinearColor(.2f,.2f,.2f,1),24,H-58,180,7);
 DrawRect(Cyan,24,H-58,180*FMath::Clamp(P->Health/P->MaxHealth,0.f,1.f),7);
 DrawText(FString::Printf(TEXT("PUNTI %d"),P->Points),Cyan,24,H-43);
 DrawText(FString::Printf(TEXT("%s  %d / %d"),*P->WeaponName(),P->Ammo,P->Reserve),White,FMath::Max(16.f,W-230),H-48,nullptr,1.3f);
 for(TActorIterator<AVarcoWaveDirector> It(GetWorld());It;++It){DrawText(FString::Printf(TEXT("ONDATA %02d"),It->Wave),Cyan,24,24,nullptr,1.4f); if(It->bVictory){DrawText(TEXT("EVACUAZIONE RIUSCITA"),Cyan,W*.25f,H*.3f,nullptr,1.5f);}else if(It->bGameOver){DrawText(TEXT("PARTITA TERMINATA"),FLinearColor::Red,W*.35f,H*.3f,nullptr,1.5f);}else if(It->bIntermission){DrawText(TEXT("PREPARATI ALLA PROSSIMA ONDATA"),Cyan,W*.25f,48);}else{DrawText(FString::Printf(TEXT("INFETTI ATTIVI %d"),It->AliveEnemies),White,24,48);}break;}
 if(P->bDowned){DrawText(TEXT("ATTENDI IL SOCCORSO"),White,W*.35f,H*.4f+24);return;}
 DrawLine(W/2-5,H/2,W/2+5,H/2,White,1);DrawLine(W/2,H/2-5,W/2,H/2+5,White,1);
 if(P->bDowned)DrawText(TEXT("OPERATORE A TERRA"),FLinearColor::Red,W*.35f,H*.4f,nullptr,1.5f);
}