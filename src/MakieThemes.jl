module MakieThemes

import Colors

export effective_rgb_from_alpha, ColorPalette

function effective_rgb_from_alpha(color::Colors.AbstractRGB{T}, alpha::Real) where T
    return Colors.RGB{T}(
        1 - alpha * (1 - color.r),
        1 - alpha * (1 - color.g),
        1 - alpha * (1 - color.b),
    )
end

struct ColorPalette{C <: Colors.Colorant}
    red   ::C
    green ::C
    blue  ::C
    purple::C
    pink  ::C
    brown ::C
    gray  ::C
    
    function ColorPalette(;
        red   ::CRed    = Colors.colorant"red",
        green ::CGreen  = Colors.colorant"green",
        blue  ::CBlue   = Colors.colorant"blue",
        purple::CPurple = Colors.colorant"purple",
        pink  ::CPink   = Colors.colorant"pink",
        brown ::CBrown  = Colors.colorant"brown",
        gray  ::CGray   = Colors.colorant"gray50",
    ) where {
        CRed    <: Colors.Colorant,
        CGreen  <: Colors.Colorant,
        CBlue   <: Colors.Colorant,
        CPurple <: Colors.Colorant,
        CPink   <: Colors.Colorant,
        CBrown  <: Colors.Colorant,
        CGray   <: Colors.Colorant,
    }
        ctype = promote_type(CRed, CGreen, CBlue, CPurple, CPink, CBrown, CGray)
        
        return new{ctype}(
            ctype(red),
            ctype(green),
            ctype(blue),
            ctype(purple),
            ctype(pink),
            ctype(brown),
            ctype(gray),
        )
    end
end

export inter_fonts, PixelScale, LineWidth, FontSize

function inter_fonts(; fontdir::String = joinpath(homedir(), "Library", "Fonts"))
    fonts = (
        regular     = joinpath(fontdir, "Inter-Regular.otf"),
        italic      = joinpath(fontdir, "Inter-Italic.otf"),
        bold        = joinpath(fontdir, "Inter-Medium.otf"),
        bold_italic = joinpath(fontdir, "Inter-MediumItalic.otf"),
    )
    
    for pth in fonts
        if !isfile(pth)
            error("Inter font file `$pth` is not found")
        end
    end
    
    return fonts
end

# Makie's unitless figure size can be treated as CSS pixels.
# 1 inch = 96 px, 1 pt = 4/3 px.
const PixelScale = (inch = 96//1, mm = (96 * 10) // 254, pt = 4//3)

struct LineWidth{T <: Real}
    regular::T
    medium ::T
    thick  ::T
end

LineWidth() = LineWidth(1)

function LineWidth(scale::Real)
    base = scale * PixelScale.pt * (1//2)
    return LineWidth(base, base * (12//10), base * (15//10))
end

struct FontSize{T <: Real}
    large  ::T
    regular::T
    small  ::T
end

FontSize() = FontSize(1)

function FontSize(scale::Real)
    base = scale * PixelScale.pt
    return FontSize(base * 7, base * 6, base * 5)
end

export PlotCanvas

@enum PlotCanvas canvas_paper=1 canvas_slide=2

end # module MakieThemes
