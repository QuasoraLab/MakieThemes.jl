module MakieThemes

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

end # module MakieThemes
