#include "VarcoEconomy.h"
FVarcoWeaponStats UVarcoEconomy::Weapon(int32 Id){
 static const TCHAR* Names[]={TEXT("M4A1"),TEXT("MP5"),TEXT("M870"),TEXT("AK-47"),TEXT("AUG"),TEXT("M249"),TEXT("COLT 1911"),TEXT("R-13 NUCLEO ZERO")};
 static const int32 Mag[]={30,30,8,30,30,72,8,4};
 static const float D[]={46,32,28,66,74,60,55,650}, R[]={.091f,.074f,.72f,.112f,.095f,.086f,.205f,1.4f}, L[]={1.86f,1.63f,.57f,2.18f,1.93f,3.8f,1.38f,3.2f};
 FVarcoWeaponStats S;if(Id<0||Id>=8)return S;
 S.Name=Names[Id];S.Magazine=Mag[Id];S.Damage=D[Id];S.Interval=R[Id];S.Reload=L[Id];return S;
}
int32 UVarcoEconomy::GatePrice(int32 Id){const int32 P[]={750,1250,1750,2500,5000};return Id>=0&&Id<5?P[Id]:-1;}
int32 UVarcoEconomy::RollMysteryBox(){const float Roll=FMath::FRand();return Roll<.2f?-1:Roll<.23f?7:FMath::RandRange(0,6);}
int32 UVarcoEconomy::PerkPrice(int32 Id){switch(Id){case 11:return 3000;case 12:return 2500;case 13:return 3500;case 17:return 2000;case 18:return 4000;case 19:return 3000;case 20:return 2500;case 21:return 2500;default:return -1;}}
