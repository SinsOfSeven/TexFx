// Made by SinsOfSeven

//#define VERTEX_SHADER
//#define PIXEL_SHADER

Texture1D<float4> IniParams : register(t120);
SamplerState sampler0 : register(s0);
Texture2D<float4> front_o0 : register(t20);
Texture2D<float4> front_o1 : register(t21);
Texture2D<float4> front_o2 : register(t22);
Texture2D<float4> front_o3 : register(t23);
Texture2D<float4> front_o4 : register(t24);
Texture2D<float4> front_o5 : register(t25);
Texture2D<float4> front_o6 : register(t26);
Texture2D<float4> front_oD : register(t29);

Texture2D<float4> back_o0 : register(t30);
Texture2D<float4> back_o1 : register(t31);
Texture2D<float4> back_o2 : register(t32);
Texture2D<float4> back_o3 : register(t33);
Texture2D<float4> back_o4 : register(t34);
Texture2D<float4> back_o5 : register(t35);
Texture2D<float4> back_o6 : register(t36);
Texture2D<float4> back_oD : register(t39);

Texture2D<float4> copy_o0 : register(t40);
Texture2D<float4> copy_o1 : register(t41);
Texture2D<float4> copy_o2 : register(t42);
Texture2D<float4> copy_o3 : register(t43);
Texture2D<float4> copy_o4 : register(t44);
Texture2D<float4> copy_o5 : register(t45);
Texture2D<float4> copy_oD : register(t49);
// Constant flags

// 1/width, 1/height, width, height
#define RT_SIZE IniParams[0].xy
#define FLIP IniParams[0].zw
#define OVERLAY_BLEND IniParams[1].x
#define OVERLAY_NON_ZERO IniParams[1].y
#define PASS IniParams[70].x


#ifdef VERTEX_SHADER

void main(
    uint vid : SV_VertexID,
    out float4 pos : SV_POSITION,
    out float2 uv  : TEXCOORD0)
{
    // Fullscreen triangle
    float2 positions[3] = {
        float2(-1.0, -1.0),
        float2(-1.0,  3.0),
        float2( 3.0, -1.0)
    };

    float2 uvs[3] = {
        float2(0.0, 1.0),
        float2(0.0, -1.0),
        float2(2.0, 1.0)
    };

    pos = float4(positions[vid], 0.5, 1.0);
    uv  = uvs[vid];
}

#endif

// float4 lerpOutput(float4 a, float4 b, float4 dm)
// {
// 	if(dm.x < dm.y) return lerp(a.xyzw, b.xyzw, 1-dm.wwww);
// 	else return a;
// }
// float lerpOutput(float a, float b, float4 dm)
// {
// 	if(dm.x < dm.y) return lerp(a.x, b.x, 1-dm.w);
// 	else return a;
// }
float compatibility(float3 a, float3 b)
{
    return pow(saturate(dot(a, b)), 4.0);
}

#ifdef PIXEL_SHADER

void main(
float4 svpos : SV_POSITION,
    float2 uv : TEXCOORD0,
	out float oD : SV_Depth,
	out float4 o0 : SV_Target0,
	out float4 o1 : SV_Target1,
	out float4 o2 : SV_Target2,
	out float o3 : SV_Target3,
	out float o4 : SV_Target4,
	out float o5 : SV_Target5
)
{
    if (FLIP.x) uv.x = 1.0 - uv.x;
    if (FLIP.y) uv.y = 1.0 - uv.y;



    float4 fo0 = front_o0.Sample(sampler0, uv).xyzw;
    float4 fo1 = front_o1.Sample(sampler0, uv).xyzw;
    float4 fo2 = front_o2.Sample(sampler0, uv).xyzw;
    float fo3 = front_o3.Sample(sampler0, uv).x;
    float fo4 = front_o4.Sample(sampler0, uv).x;
    float fo5 = front_o5.Sample(sampler0, uv).x;
    float4 fo6 = front_o6.Sample(sampler0, uv).xyzw;
    float foD = front_oD.Sample(sampler0, uv).x;

    float4 bo0 = back_o0.Sample(sampler0, uv).xyzw;
    float4 bo1 = back_o1.Sample(sampler0, uv).xyzw;
    float4 bo2 = back_o2.Sample(sampler0, uv).xyzw;
    float bo3 = back_o3.Sample(sampler0, uv).x;
    float bo4 = back_o4.Sample(sampler0, uv).x;
    float bo5 = back_o5.Sample(sampler0, uv).x;
    float4 bo6 = back_o6.Sample(sampler0, uv).xyzw;
    float boD = back_oD.Sample(sampler0, uv).x;

    float4 co0 = copy_o0.Sample(sampler0, uv).xyzw;
    float4 co1 = copy_o1.Sample(sampler0, uv).xyzw;
    float4 co2 = copy_o2.Sample(sampler0, uv).xyzw;
    float co3 = copy_o3.Sample(sampler0, uv).x;
    float co4 = copy_o4.Sample(sampler0, uv).x;
    float co5 = copy_o5.Sample(sampler0, uv).x;
    float coD = copy_oD.Sample(sampler0, uv).x;

    // discards on opaque
    if (coD >= foD && coD >= boD) { discard; }
    // not sure if this should be the final depth yet
    oD = coD*(coD >= foD || coD >= boD) + max(foD, boD)*(foD > coD || boD > coD);
// R Is outer Faces on back
// G Is inner Faces on back
// W Is alpha Faces on back

// R is inner Faces on front
// G is outer Faces on front
// W is alpha Faces on front
// if ()
    float Af = saturate(fo6.w);
    float Ab = saturate(bo6.w);
    float wb = Ab;
    float wf = Af * (1.0 - Ab);

    if (foD >= boD) {
        float A = Af + Ab*(1-Af);
        if (A == 1.0 || A == 0.0) {discard;}
        o1.rgb =
        fo1.rgb * Af
        + bo1.rgb * Ab * (1.0 - Af)
        + co1.rgb * (1.0 - Af) * (1.0 - Ab);
        
        o2.rgb =
        fo2.rgb * Af
        + bo2.rgb * Ab * (1.0 - Af)
        + co2.rgb * (1.0 - Af) * (1.0 - Ab);

        o3 =
        fo3 * Af
        + bo3 * Ab * (1.0 - Af)
        + co3 * (1.0 - Af) * (1.0 - Ab);

        o4 =
        fo4 * Af
        + bo4 * Ab * (1.0 - Af)
        + co4 * (1.0 - Af) * (1.0 - Ab);

        o5 =
        fo5 * Af
        + bo5 * Ab * (1.0 - Af)
        + co5 * (1.0 - Af) * (1.0 - Ab);

    } else {
        float A = Ab + Af*(1-Ab);
        if (A == 1.0 || A == 0.0) {discard;}
        o1.rgb =
        bo1.rgb * Ab
        + fo1.rgb * Af * (1.0 - Ab)
        + co1.rgb * (1.0 - Ab) * (1.0 - Af);
        
        o2.rgb =
        bo2.rgb * Ab
        + fo2.rgb * Af * (1.0 - Ab)
        + co2.rgb * (1.0 - Ab) * (1.0 - Af);

        o3 =
        bo3 * Ab
        + fo3 * Af * (1.0 - Ab)
        + co3 * (1.0 - Ab) * (1.0 - Af);

        o4 =
        bo4 * Ab
        + fo4 * Af * (1.0 - Ab)
        + co4 * (1.0 - Ab) * (1.0 - Af);

        o5 =
        bo5 * Ab
        + fo5 * Af * (1.0 - Ab)
        + co5 * (1.0 - Ab) * (1.0 - Af);

        wb = Ab;
        wf = Af * (1.0 - Ab);
    }
    // o0.rgb = co0.rgb*(coD >= foD || coD >= boD);
    // o0.rgb += bo0.rgb*((foD > coD) &&  (foD >= boD));
    // o0.rgb += bo0.rgb*((boD > coD) &&  (boD > foD));
    float wo = (1.0 - Af) * (1.0 - Ab);
    float3 No = normalize(co0.xyz * 2 - 1);
    float3 Nf = normalize(fo0.xyz * 2 - 1);
    float3 Nb = normalize(bo0.xyz * 2 - 1);
    float sfb = pow(saturate(dot(Nf, Nb)), 8.0);
    float sfo = pow(saturate(dot(Nf, No)), 8.0);
    float sbo = pow(saturate(dot(Nb, No)), 8.0);

    float3 N =
        Nf * wf * sfb * sfo +
        Nb * wb * sfb * sbo +
        No * wo * sfo * sbo;

    o0.rgb = normalize(N * 0.5 + 0.5);


    
    o0.a = co0.a*(coD >= foD || coD >= boD) + max(fo0.a, bo0.a)*(foD > coD || boD > coD);
    o1.a = 0.2;
    o2.a = 0.0;
    // o3.x = 0.0;
	// o4.x = 0.0;
	// o5.x = 0.0;
    // oD = 1.0;

    return;


    float4 blend = float4(
        0.0,
        (foD.x>=coD.x),
        (coD.x>foD.x),
        fo6.w + bo6.w*(1-fo6.w)
    );


    float x = (coD.x >= foD.x) ? 1 : blend.w;
    // if (coD.x < 1.0/pow(2,12.0)) {discard;}
    if (foD.x > boD.x) {
        if (bo6.g < 0) {discard;}
    } else {
        if (fo6.r < 0) {discard;}
    }
    // fo1.rgb = fo1.rgb*fo6.w + bo1.rgb*bo6.w*(1-fo6.w);
    // fo2.rgb = fo2.rgb*fo6.w + bo1.rgb*bo6.w*(1-fo6.w);


    // Front over back
    o1.rgb =
      fo1.rgb * Af
    + bo1.rgb * Ab * (1.0 - Af)
    + co1.rgb * (1.0 - Af) * (1.0 - Ab);
    
    o2.rgb =
      fo2.rgb * Af
    + bo2.rgb * Ab * (1.0 - Af)
    + co2.rgb * (1.0 - Af) * (1.0 - Ab);
    // fo1.a = fo6.w + bo6.w*(1-fo6.w);
    // fo2.a = fo6.w + bo6.w*(1-fo6.w);

    // o0.xyzw = float4(fo0.xyzw);
    // o1.xyzw = float4(fo1.xyzw);
    // o2.xyzw = float4(fo2.xyzw);
    // o3.x = float(fo3.x);
    // o4.x = float(fo4.x);
    // o5.x = float(fo5.x);
    oD.x = max(foD.x,boD.x);
    // oD.x = foD.x;
	o0.xyzw = lerp(fo0.xyzw,co0.xyzw,(float4)blend.w).xyzw;
    o0.w = fo0.w * blend.y  + co0.w * blend.z;
    // o1.xyzw = lerp(fo1.xyzx, co1.xyzx, (float4)blend.w).xyzw;
    // o2.xyzw = lerp(fo2.xyzx, co2.xyzx, (float4)blend.w).xyzw;
    // co1.rgb = 0.2126*co1.r+0.7152*co1.g+0.0722*co1.b;
    // co2.rgb = 0.2126*co2.r+0.7152*co2.g+0.0722*co2.b;
    // co1.rgb *= fo1.xyz;
    // o1.xyz = co1.rgb;
    o1.w = fo1.w * blend.y + co1.w * blend.z;
    o1.w = max(fo1.w, co1.w);
    // o1.w = min(o1.w*(1-blend.w),fo1.w*(1-blend.w));
    o2.w = fo2.w * blend.y + co2.w * blend.z;
	o3.x = lerp(fo3,co3,blend.w);
	o4.x = lerp(fo4,co4,blend.w);
	o5.x = lerp(fo5,co5,blend.w);
	o3.x = 0.0;
	o4.x = 0.0;
	o5.x = 0.0;
    return;
}
#endif