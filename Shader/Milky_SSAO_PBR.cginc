// Ref: https://learnopengl.com/PBR/Lighting
//      PBR fucntions converted from glsl to hlsl

float DistributionGGX(float roughness)
{
    float a      = roughness*roughness;
    float a2     = a*a;
    float NdotH  = max(gLightData.dotNH, 0.0);
    float NdotH2 = NdotH*NdotH;
	
    float num   = a2;
    float denom = (NdotH2 * (a2 - 1.0) + 1.0);
    denom = PI * denom * denom;
	
    return num / denom;
}

float GeometrySchlickGGX(float NdotV, float roughness)
{
    float r = (roughness + 1.0);
    float k = (r*r) / 8.0;

    float num   = NdotV;
    float denom = NdotV * (1.0 - k) + k;
	
    return num / denom;
}
float GeometrySmith(float roughness)
{
    float NdotV = max(gLightData.dotNV, 0.0);
    float NdotL = max(gLightData.dotNL, 0.0);
    float ggx2  = GeometrySchlickGGX(NdotV, roughness);
    float ggx1  = GeometrySchlickGGX(NdotL, roughness);
	
    return ggx1 * ggx2;
}


float3 fresnelSchlick(float cosTheta, float3 F0)
{
    return F0 + (1.0 - F0) * pow(saturate(1.0 - cosTheta), 5.0);
}  


float3 PBR_Specular(float3 albedo,
                    float metallic, 
                    float roughness, 
                    float _light_distance, 
                    float _amb_lgt_inf,
                    out float3 _kD)
{
    float3 N = gLightData.N;
    float3 V = gLightData.V;

    float3 F0 = float3(0.04,0.04,0.04); 
    F0 = lerp(F0, albedo, metallic);


    // calculate per-light radiance
    float distance    = max(_light_distance, 0.005);

    // TODO: This is for point lights, for directional, let attenuation be linearly
    //       affected by distance
    //       float attenuation = 1.0 / (distance * distance);

    #if defined(FORWARD_BASE)
        float attenuation = 1.0 / (distance);
    #endif

    #if defined(FORWARD_ADD)
        float attenuation = gLightData.L_unity_att * (1.0 / (distance));
    #endif 
    
    //float ambient_color = float4(unity_SHAr.w, unity_SHAg.w, unity_SHAb.w, 1);

    float3 light_col =  gLightData.L_col;
    float3 radiance     = light_col.xyz * attenuation;
    //radiance = lerp(radiance, radiance * ambient_color, _amb_lgt_inf);

    
    // cook-torrance brdf
    float NDF = DistributionGGX(roughness);        
    float G   = GeometrySmith(roughness);      
    float3 F    = fresnelSchlick(max(gLightData.dotHV, 0.0), F0);       
    

    float3 kS = F;
    float3 kD = float3(1,1,1) - kS * max(gLightData.dotNL, 0.0);
    kD *= 1.0 - metallic;
    _kD = kD;
    
    float3 numerator    = NDF * G * F;
    float denominator = 4.0 * max(gLightData.dotNV, 0.0) * max(gLightData.dotNL, 0.0) + 0.0001;
    float3 specular     = numerator / denominator;  

    float NdotL = max(gLightData.dotNL, 0.0);   
    return saturate(specular * radiance * NdotL); 
        
    // add to outgoing radiance Lo           
    //return (kD * albedo / PI + specular) * radiance * NdotL; 
    
}