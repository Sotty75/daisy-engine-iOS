//
//  DSGeometry.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGeometry.h"

@implementation DSGeometry

- (id) init
{
    if (self = [super init])
    {
        m_rendererVersion = [DSGlobalSettings getInstance].RendererVersion;
        m_shaderManager = [DSShaderManager getInstance];
        m_resourceManager = [DSResourceManager getInstance];
        
        translation = 0.0f;
    }
    
    return self;
}

- (void) render
{
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    
    if (m_rendererVersion == OpenGLES11)
    {
        //...clear all the buffers (color, depth, stencil)
        glClearColor(0.5f, 0.5f, 0.5f, 1.0f);
        glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT);
        
        //glMatrixMode(GL_TEXTURE);
        //glTranslatef(0.0025f, 0.0025, 0);
        
        //...set the light position
        glMatrixMode(GL_MODELVIEW);
        glLoadIdentity();
        GLKVector4 lighPosition = GLKVector4Make(0.25f, 0.25f, 1.0f, 0);    
        glLightfv(GL_LIGHT0, GL_POSITION, lighPosition.v);
        
        //...set the model-view transform

        GLKMatrix4 rotation = GLKMatrix4MakeWithQuaternion(settings.CurrentVisual->Orientation);
        GLKMatrix4 modelview = GLKMatrix4Multiply(m_translation, rotation);
        glLoadMatrixf(modelview.m);
        
        //...set the color
        GLKVector3 color = GLKVector3MultiplyScalar((settings.CurrentVisual->Color), 1.0);
        GLKVector4 diffuse = GLKVector4Make(color.x, color.y, color.z, 1);
        glMaterialfv(GL_FRONT_AND_BACK, GL_DIFFUSE, diffuse.v);
        // glColor4f(color.r, color.g, color.b, 1);
    }
    else if (m_rendererVersion == OpenGLES20)
    {
        glClearColor(0.5f, 0.5f, 0.5f, 1.0f); 
        glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT);
        
        //...set the texture transform
        translation = 0.0f;
        
        
        // GLKMatrix2 trans = GLKMatrix4GetMatrix2(GLKMatrix4MakeTranslation(translation, 0, 0));
        GLKVector2 trans = GLKVector2Make(translation, translation);
        glUniform2fv(m_shaderManager.m_uniforms.TextureTransform, 1, trans.v); //(m_uniforms.TextureTransform, 1, 0, trans.m);
         
         //...set the light position
         GLKVector4 lightPosition = GLKVector4Make(20, 20, 20, 0);
         glUniform3fv(m_shaderManager.m_uniforms.LightPosition, 1, lightPosition.v);
         
         //...set the model-view transform
         GLKMatrix4 rotation = GLKMatrix4MakeWithQuaternion(settings.CurrentVisual->Orientation);
         GLKMatrix4 modelview = GLKMatrix4Multiply(m_translation, rotation);
         glUniformMatrix4fv(m_shaderManager.m_uniforms.ModelView, 1, 0, modelview.m);
         
         // ...set the normal matrix
         // it is orthogonal, so its Inverse-Transpose is itself!
         GLKMatrix3 normalMatrix = GLKMatrix4GetMatrix3(modelview);
         glUniformMatrix3fv(m_shaderManager.m_uniforms.NormalMatrix, 1, 0, normalMatrix.m);
                  
         //...set the diffuse color
         GLKVector3 color = GLKVector3MultiplyScalar(settings.CurrentVisual->Color, 1.0);
         glVertexAttrib4f(m_shaderManager.m_attributes.Diffuse, color.x, color.y, color.z, 1); 
    }

    
    GLint stride = 8 * sizeof(GLfloat);
    const GLvoid* normalOffset = (const GLvoid*)sizeof(GLKVector3);
    const GLvoid* textOffset = (const GLvoid*)(2*sizeof(GLKVector3));
    glBindBuffer(GL_ARRAY_BUFFER, VertexBuffer);
    
    if (m_rendererVersion == OpenGLES11)
    {
        glVertexPointer(3, GL_FLOAT, stride, 0);
        glNormalPointer(GL_FLOAT, stride, normalOffset);
        glTexCoordPointer(2, GL_FLOAT, stride, textOffset);
    }
    else if (m_rendererVersion == OpenGLES20)
    {
        glVertexAttribPointer(m_shaderManager.m_attributes.Position, 3, GL_FLOAT, GL_FALSE, stride, 0);
        glVertexAttribPointer(m_shaderManager.m_attributes.Normal, 3, GL_FLOAT, GL_FALSE, stride, normalOffset);
        glVertexAttribPointer(m_shaderManager.m_attributes.TextureCoord, 2, GL_FLOAT, GL_FALSE, stride, textOffset);
    }
    
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, IndexBuffer);
    glDrawElements(GL_TRIANGLES, IndexCount, GL_UNSIGNED_SHORT, 0);
}

- (void) createFromMesh:(DSMeshSurface*)mesh
{
    //...create the VBO for the vertices
    GLfloat *vertices;
    [mesh generateVertices:&vertices withFlag:3];
    GLuint vertexBuffer;
    glGenBuffers(1, &vertexBuffer);
    glBindBuffer(GL_ARRAY_BUFFER, vertexBuffer);
    glBufferData(GL_ARRAY_BUFFER, [mesh getVertexBufferSize] * sizeof(vertices[0]),
                 &vertices[0], GL_STATIC_DRAW);
    
    //...create a new VBO for the indices
    GLuint indexBuffer;
    GLushort *indices;
    int indexCount = [mesh getTriangleIndexCount];
    [mesh generateTriangleIndices:&indices];
    glGenBuffers(1, &indexBuffer);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, indexBuffer);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, [mesh getIndexBufferSize]*sizeof(GLuint),
                 &indices[0], GL_STATIC_DRAW);
    
    //...fill the geometry information
    VertexBuffer = vertexBuffer;
    IndexBuffer = indexBuffer;
    IndexCount = indexCount;
    drawableName = mesh->m_name;
    
    if (m_rendererVersion == OpenGLES11)
    {
        glGenTextures(1, &m_gridTexture);
        glBindTexture(GL_TEXTURE_2D, m_gridTexture);
        glTexParameteri(GL_TEXTURE_2D, GL_GENERATE_MIPMAP, GL_TRUE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
        
        [m_resourceManager loadPngImage:[mesh getTextureName]];
        void *pixels = [m_resourceManager getImageDataPointer];
        GLKVector2 size = [m_resourceManager getImageSize];
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, size.x, size.y, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
        [m_resourceManager unloadImage];
        
        glEnableClientState(GL_VERTEX_ARRAY);
        glEnableClientState(GL_NORMAL_ARRAY);
        glEnableClientState(GL_TEXTURE_COORD_ARRAY);
        glEnable(GL_LIGHTING);
        glEnable(GL_LIGHT0);
        glEnable(GL_DEPTH_TEST);
        glEnable(GL_TEXTURE_2D);
        
        GLKVector4 specular = GLKVector4Make(0.5f, 0.5f, 0.5f, 1);
        glMaterialfv(GL_FRONT_AND_BACK, GL_SPECULAR, specular.v);
        glMaterialf(GL_FRONT_AND_BACK, GL_SHININESS, 50.0f);
        
        m_translation = GLKMatrix4MakeTranslation(0, 0, -7);
    }
    else if (m_rendererVersion == OpenGLES20)
    {
        //...load the texture
        glGenTextures(1, &m_gridTexture);
        glBindTexture(GL_TEXTURE_2D, m_gridTexture);;
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
        
        [m_resourceManager loadPngImage:[mesh getTextureName]];
        void *pixels = [m_resourceManager getImageDataPointer];
        GLKVector2 size = [m_resourceManager getImageSize];
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, size.x, size.y, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
        [m_resourceManager unloadImage];
        glGenerateMipmap(GL_TEXTURE_2D);
        
        //...initialize various states
        glEnableVertexAttribArray(m_shaderManager.m_attributes.Position);
        glEnableVertexAttribArray(m_shaderManager.m_attributes.Normal);
        glEnableVertexAttribArray(m_shaderManager.m_attributes.TextureCoord);
        glEnable(GL_DEPTH_TEST);
        
        
        // Set up some matrices.
        m_translation = GLKMatrix4MakeTranslation(0, 0, -7);
    }

}

- (void) createFromSurface:(DSSurface*)surface withTexture:(NSString *)filename 
{
    //...create the VBO for the vertices
    GLfloat *vertices;
    [surface generateVertices:&vertices withFlag:3];
    GLuint vertexBuffer;
    glGenBuffers(1, &vertexBuffer);
    glBindBuffer(GL_ARRAY_BUFFER, vertexBuffer);
    glBufferData(GL_ARRAY_BUFFER, [surface getVertexBufferSize] * sizeof(vertices[0]), 
                 &vertices[0], GL_STATIC_DRAW);
    
    //...create a new VBO for the indices
    GLuint indexBuffer;
    GLushort *indices;
    int indexCount = [surface getTriangleIndexCount];
    [surface generateTriangleIndices:&indices];
    glGenBuffers(1, &indexBuffer);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, indexBuffer);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, [surface getIndexBufferSize]*sizeof(GLuint), 
                 &indices[0], GL_STATIC_DRAW);
    
    //...fill the geometry information
    VertexBuffer = vertexBuffer;
    IndexBuffer = indexBuffer;
    IndexCount = indexCount;
    drawableName = surface->m_name;
    
    if (m_rendererVersion == OpenGLES11)
    {
        glGenTextures(1, &m_gridTexture);
        glBindTexture(GL_TEXTURE_2D, m_gridTexture);
        glTexParameteri(GL_TEXTURE_2D, GL_GENERATE_MIPMAP, GL_TRUE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
        
        [m_resourceManager loadPngImage:filename];
        void *pixels = [m_resourceManager getImageDataPointer];
        GLKVector2 size = [m_resourceManager getImageSize];
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, size.x, size.y, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
        [m_resourceManager unloadImage];
        
        glEnableClientState(GL_VERTEX_ARRAY);
        glEnableClientState(GL_NORMAL_ARRAY);
        glEnableClientState(GL_TEXTURE_COORD_ARRAY);
        glEnable(GL_LIGHTING);
        glEnable(GL_LIGHT0);
        glEnable(GL_DEPTH_TEST);
        glEnable(GL_TEXTURE_2D);
        
        GLKVector4 specular = GLKVector4Make(1.0f, 1.0f, 1.0f, 1);
        glMaterialfv(GL_FRONT_AND_BACK, GL_SPECULAR, specular.v);
        glMaterialf(GL_FRONT_AND_BACK, GL_SHININESS, 50.0f);
        
        m_translation = GLKMatrix4MakeTranslation(0, 0, -7);
    }
    else if (m_rendererVersion == OpenGLES20)
    {
        //...load the texture
        glGenTextures(1, &m_gridTexture);
        glBindTexture(GL_TEXTURE_2D, m_gridTexture);;
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
        
        [m_resourceManager loadPngImage:filename];
        void *pixels = [m_resourceManager getImageDataPointer];
        GLKVector2 size = [m_resourceManager getImageSize];
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, size.x, size.y, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
        [m_resourceManager unloadImage];
        glGenerateMipmap(GL_TEXTURE_2D);

        
        //...initialize various states
        glEnableVertexAttribArray(m_shaderManager.m_attributes.Position);
        glEnableVertexAttribArray(m_shaderManager.m_attributes.Normal);
        glEnableVertexAttribArray(m_shaderManager.m_attributes.TextureCoord);
        glEnable(GL_DEPTH_TEST);
        
        
        // Set up some matrices.
        m_translation = GLKMatrix4MakeTranslation(0, 0, -7);
    }
}

- (void) setQuartzTexture
{
    DSTextureDescription description = [[DSResourceManager getInstance] generateQuartzCircle];
    
    GLenum format = GL_RGB;
    
    switch (description.Format)
    {
        case TextureFormatGray: 
            format = GL_LUMINANCE; 
            break;
        case TextureFormatGrayAlpha: 
            format = GL_LUMINANCE_ALPHA; 
            break;
        case TextureFormatRGB:
            format = GL_RGB;
            break;
        case TextureFormatRGBA:
            format = GL_RGBA;
            break;
        default:
            NSLog(@"Unsupported texture format.");
    }
    
    GLenum type = GL_UNSIGNED_BYTE;
    switch (description.BitsPerComponent)
    {
        case 8:
            type = GL_UNSIGNED_BYTE;
            break;
        case 4:
            if (format == GL_RGBA)
            {
                type = GL_UNSIGNED_SHORT_4_4_4_4;
                break;
            }
            // intentionally fall through
        default:
            NSLog(@"Unsupported format.");
    }
    
    void *data = [[DSResourceManager getInstance] getImageDataPointer];
    GLKVector2 size = description.Size;
    glTexImage2D(GL_TEXTURE_2D, 0, format, size.x, size.y, 0, format, type, data);
    [[DSResourceManager getInstance] unloadImage];
}

- (void) setTextureFromFile:(NSString *)filename ofType:(NSString*)filetype usingPot:(BOOL)potEnabled;
{
    
    NSString *fullName = [[filename stringByAppendingString:@"."] stringByAppendingString:filetype];
    
    
    DSTextureDescription description;
    
    if (!potEnabled) 
    {
        description = [[DSResourceManager getInstance] loadQuartzImage:fullName];
    }
    else 
    {
        description = [[DSResourceManager getInstance] loadQuartzPotImage:fullName];
    }
    
    
    GLenum format = GL_RGB;
    
    switch (description.Format)
    {
        case TextureFormatGray: 
            format = GL_LUMINANCE; 
            break;
        case TextureFormatGrayAlpha: 
            format = GL_LUMINANCE_ALPHA; 
            break;
        case TextureFormatRGB:
            format = GL_RGB;
            break;
        case TextureFormatRGBA:
            format = GL_RGBA;
            break;
        default:
            NSLog(@"Unsupported texture format.");
    }
    
    GLenum type = GL_UNSIGNED_BYTE;
    switch (description.BitsPerComponent)
    {
        case 8:
            type = GL_UNSIGNED_BYTE;
            break;
        case 4:
            if (format == GL_RGBA)
            {
                type = GL_UNSIGNED_SHORT_4_4_4_4;
                break;
            }
            // intentionally fall through
        default:
            NSLog(@"Unsupported format.");
    }
    
    void *data = [[DSResourceManager getInstance] getImageDataPointer];
    GLKVector2 size = description.Size;
    glTexImage2D(GL_TEXTURE_2D, 0, format, size.x, size.y, 0, format, type, data);
    [[DSResourceManager getInstance] unloadImage];
}

- (void) setPngTexture:(NSString *)filename
{
    DSTextureDescription description = [[DSResourceManager getInstance] loadPngImage:filename];
    
    GLenum format = GL_RGB;
    
    switch (description.Format)
    {
        case TextureFormatGray: 
            format = GL_LUMINANCE; 
            break;
        case TextureFormatGrayAlpha: 
            format = GL_LUMINANCE_ALPHA; 
            break;
        case TextureFormatRGB:
            format = GL_RGB;
            break;
        case TextureFormatRGBA:
            format = GL_RGBA;
            break;
        default:
            NSLog(@"Unsupported texture format.");
    }
    
    GLenum type = GL_UNSIGNED_BYTE;
    switch (description.BitsPerComponent)
    {
        case 8:
            type = GL_UNSIGNED_BYTE;
            break;
        case 4:
            if (format == GL_RGBA)
            {
                type = GL_UNSIGNED_SHORT_4_4_4_4;
                break;
            }
            // intentionally fall through
        default:
            NSLog(@"Unsupported format.");
    }
    
    void *data = [[DSResourceManager getInstance] getImageDataPointer];
    GLKVector2 size = description.Size;
    glTexImage2D(GL_TEXTURE_2D, 0, format, size.x, size.y, 0, format, type, data);
    [[DSResourceManager getInstance] unloadImage];
}

- (void) setPrvTexture:(NSString *)filename
{
    DSTextureDescription description = [[DSResourceManager getInstance] loadPvrImage:filename];
    
    unsigned char* data = (unsigned char*)[m_resourceManager getImageDataPointer];
    int width = description.Size.x;
    int height = description.Size.y;
    
    int bitsPerPixel;
    GLenum format;
    bool compressed = NO;
    
    switch (description.Format)
    {
        case TextureFormatPvrtcRgb2:
        case TextureFormatPvrtcRgba2:
        case TextureFormatPvrtcRgb4:
        case TextureFormatPvrtcRgba4:
            compressed = YES;
            break;
        default:
            compressed = NO;
            break;
    }
    
    if (!compressed)
    {
        GLenum type;
        
        switch (description.Format)
        {
            case TextureFormatRGBA: 
                format = GL_RGBA;
                type = GL_UNSIGNED_SHORT_4_4_4_4;
                bitsPerPixel = 16;
                break;
            case TextureFormat565: 
                format = GL_RGB;
                type = GL_UNSIGNED_SHORT_5_6_5;
                bitsPerPixel = 16;
                break;
            case TextureFormat5551:
                format = GL_RGBA;
                type = GL_UNSIGNED_SHORT_5_5_5_1;
                bitsPerPixel = 16;
                break;
            default:
                format = GL_RGBA;
                type = GL_UNSIGNED_SHORT_4_4_4_4;
                bitsPerPixel = 16;
                break;
        }
        
        for (int level = 0; width > 0 && height > 0; ++level) 
        {
            GLsizei size = MAX(32, width*height*bitsPerPixel/8);
            glTexImage2D(GL_TEXTURE_2D, level, format, width, height, 0, format, type, data);
            data += size;
            width >>= 1;
            height >>= 1;
        }
    }
    else
    {
        switch (description.Format)
        {
            case TextureFormatPvrtcRgba2: 
                bitsPerPixel = 2;
                format = GL_COMPRESSED_RGBA_PVRTC_2BPPV1_IMG; 
                break;
            case TextureFormatPvrtcRgb2: 
                bitsPerPixel = 2;
                format = GL_COMPRESSED_RGB_PVRTC_2BPPV1_IMG; 
                break;
            case TextureFormatPvrtcRgba4:
                bitsPerPixel = 4;
                format = GL_COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;
                break;
            case TextureFormatPvrtcRgb4:
                bitsPerPixel = 4;
                format = GL_COMPRESSED_RGB_PVRTC_4BPPV1_IMG;
                break;
            default:
                NSLog(@"Unsupported texture format.");
        }
        
        for (int level = 0; width > 0 && height > 0; ++level) 
        {
            GLsizei size = MAX(32, width*height*bitsPerPixel/8);
            glCompressedTexImage2D(GL_TEXTURE_2D, level, format, width, height, 0, size, data);
            data += size;
            width >>= 1;
            height >>= 1;
        }
        
    }
    
    [[DSResourceManager getInstance] unloadImage];
}

@end
