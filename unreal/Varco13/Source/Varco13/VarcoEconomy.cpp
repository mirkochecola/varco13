#include "VarcoEconomy.h"
FVarcoWeaponStats UVarcoEconomy::Weapon(int32 Id){
 static const TCHAR* Names[]={TEXT("M4A1"),TEXT("MP5"),TEXT("M870"),TEXT("AK-47"),TEXT("AUG"),TEXT("M249"),TEXT("COLT 1911")};
 static const int32 Mag[]={30,30,8,30,30,72,8};
 static const float D[]={46,32,28,66,74,60,55}, R[]={.091f,.074f,.72f,.112f,.095f,.086f,.205f}, L[]={1.86f,1.63f,.57f,2.18f,1.93f,3.8f,1.38f};
 FVarcoWeaponStats S;if(Id<0||Id>=7)return S;
 S.Name=Names[Id];S.Magazine=Mag[Id];S.Damage=D[Id];S.Interval=R[Id];S.Reload=L[Id];return S;
}
int32 UVarcoEconomy::GatePrice(int32 Id){const int32 P[]={750,1250,1750,2500,5000};return Id>=0&&Id<5?P[Id]:-1;}
int32 UVarcoEconomy::RollMysteryBox(){return FMath::FRand()<.2f?-1:FMath::RandRange(0,6);}
int32 UVarcoEconomy::PerkPrice(int32 Id){switch(Id){case 11:return 3000;case 12:return 2500;case 13:return 3500;case 17:return 2000;default:return -1;}}
