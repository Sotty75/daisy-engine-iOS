attribute vec4 VertexPosition;
attribute vec3 VertexNormal;
attribute vec2 VertexTextureUVs;
attribute vec3 MaterialDiffuseColor;
attribute vec3 MaterialSpecularColor;
attribute vec3 MaterialAmbientColor;
attribute vec3 MaterialEmissiveColor;
attribute float MaterialShininess;

uniform bool IsLightingEnabled;
uniform mat4 Projection;
uniform mat4 ModelView;
uniform mat3 NormalMatrix;
uniform vec2 TextureModifier;
uniform vec3 LightPosition;

varying vec4 DestinationColor;
varying vec2 TextureCoordOut;

void main(void)
{
    vec3 N = NormalMatrix*VertexNormal;
    vec3 L = normalize(LightPosition);
    vec3 E = vec3(0, 0, 1);
    vec3 H = normalize(L + E);
    
    float df = max(0.0, dot(N, L));
    float sf = max(0.0, dot(N, H));
    sf = pow(sf, MaterialShininess);

    vec3 color = vec3(1, 1, 1);
    
    if (IsLightingEnabled)
        color = MaterialAmbientColor + df*MaterialDiffuseColor + sf*MaterialSpecularColor;
        
    DestinationColor = vec4(color, 1);
    gl_Position = Projection * ModelView * VertexPosition;
    TextureCoordOut = VertexTextureUVs + TextureModifier;
}