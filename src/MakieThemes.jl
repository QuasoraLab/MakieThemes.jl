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

export PointBounds, point_bounds, merge_bounds, uniaspect_limits

# Handling Axis(..., aspect = DataAspect(), ...)
struct PointBounds
    xlims::NTuple{2, Float64}
    ylims::NTuple{2, Float64}
end

function point_bounds(points::AbstractVector{V}) where V <: AbstractVector
	xmin, xmax = Inf32, -Inf32
	ymin, ymax = Inf32, -Inf32

	for point in points
		xmin = min(xmin, point[1])
		xmax = max(xmax, point[1])
		ymin = min(ymin, point[2])
		ymax = max(ymax, point[2])
	end

	return PointBounds(
		(Float64(xmin), Float64(xmax)),
		(Float64(ymin), Float64(ymax)),
	)
end

function merge_bounds(bounds::PointBounds...)
	length(bounds) != 0 || error("")

	xmin, xmax = Inf64, -Inf64
	ymin, ymax = Inf64, -Inf64

	for b in bounds
		xmin = min(xmin, b.xlims[1])
		xmax = max(xmax, b.xlims[2])
		ymin = min(ymin, b.ylims[1])
		ymax = max(ymax, b.ylims[2])
	end

	xmin = min(xmin, 0.0)
	xmax = max(xmax, 0.0)
	ymin = min(ymin, 0.0)
	ymax = max(ymax, 0.0)

	return PointBounds( (xmin, xmax), (ymin, ymax), )
end

function uniaspect_limits(
	bounds ::PointBounds,
	xmargin::Tuple{<:Real, <:Real},
	ymargin::Tuple{<:Real, <:Real};
	aspect ::Real = 4 // 3,
)
	xsep = bounds.xlims[2] - bounds.xlims[1]
	ysep = bounds.ylims[2] - bounds.ylims[1]

	x_lo = bounds.xlims[1] - xsep * xmargin[1]
	y_lo = bounds.ylims[1] - ysep * ymargin[1]
	x_hi = bounds.xlims[2] + xsep * xmargin[2]
	y_hi = bounds.ylims[2] + ysep * ymargin[2]

	padded_xsep   = x_hi - x_lo
	padded_ysep   = y_hi - y_lo
	padded_aspect = padded_xsep / padded_ysep

	if padded_aspect < aspect # xsep is too short
		x_hi = x_lo + aspect * padded_ysep
	end
	
	if padded_aspect > aspect # ysep is too short
		y_hi = y_lo + padded_xsep / aspect
	end

	return PointBounds( (x_lo, x_hi), (y_lo, y_hi), )
end

end # module MakieThemes
