#include "VarcoPowerSwitch.h"
#include "Components/StaticMeshComponent.h"
#include "Components/PointLightComponent.h"
#include "Engine/PointLight.h"
#include "Engine/StaticMesh.h"
#include "UObject/ConstructorHelpers.h"
AVarcoPowerSwitch::AVarcoPowerSwitch(){
 Mesh=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Panel"));SetRootComponent(Mesh);
 static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
 if(Cube.Succeeded())Mesh->SetStaticMesh(Cube.Object);
 Mesh->SetRelativeScale3D(FVector(.25,.65,.85));Mesh->SetCollisionProfileName(TEXT("BlockAll"));
}
void AVarcoPowerSwitch::Activate(){
 if(bPowered)return;bPowered=true;
 for(const auto& L:PoweredLights)if(IsValid(L.Get()))if(auto* C=L->FindComponentByClass<UPointLightComponent>())C->SetVisibility(true);
}