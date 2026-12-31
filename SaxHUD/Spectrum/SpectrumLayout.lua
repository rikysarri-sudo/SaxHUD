function Initialize()
    return true
end

function Update()
    local visible = tonumber(SKIN:GetVariable('visibleBars', '32')) or 32
    if visible < 1 then visible = 1 elseif visible > 32 then visible = 32 end

    local mirror = tonumber(SKIN:GetVariable('mirror', '1')) or 0
    local barW = tonumber(SKIN:GetVariable('barW', '4')) or 4
    local barGap = tonumber(SKIN:GetVariable('barGap', '2')) or 2
    local maxH = tonumber(SKIN:GetVariable('maxH', '90')) or 90
    local orient = SKIN:GetVariable('orientation', 'horizontal')
    local colorRGB = SKIN:GetVariable('colorRGB', '0,80,255')
    local barAlpha = tonumber(SKIN:GetVariable('barAlpha', '255')) or 255
    local ghostAlpha = tonumber(SKIN:GetVariable('ghostAlpha', '45')) or 45

    local totalBars = (mirror == 1) and (visible * 2) or visible
    if totalBars > 64 then totalBars = 64 end

    local step = barW + barGap

    for i = 0, 63 do
        local meterName = 'Bar' .. i

        if i >= totalBars then
            SKIN:Bang('!HideMeter', meterName)
        else
            SKIN:Bang('!ShowMeter', meterName)

            local srcIdx = i
            if mirror == 1 then
                if i < visible then
                    srcIdx = (visible - 1) - i
                else
                    srcIdx = i - visible
                end
            end

            local bandMeasure = SKIN:GetMeasure('Band' .. srcIdx)
            local ghostMeasure = SKIN:GetMeasure('Ghost' .. srcIdx)

            local bandVal = bandMeasure and bandMeasure:GetValue() or 0
            local ghostVal = ghostMeasure and ghostMeasure:GetValue() or 0

            if bandVal < 0 then bandVal = 0 elseif bandVal > 1 then bandVal = 1 end
            if ghostVal < 0 then ghostVal = 0 elseif ghostVal > 1 then ghostVal = 1 end

            local bandLen = bandVal * maxH
            local ghostLen = ghostVal * maxH

            local x, y, ghostRect, bandRect

            if orient == 'left' then
                x = 0
                y = i * step
                ghostRect = string.format('Rectangle 0,0,%.2f,%d,1,1 | Fill Color %s,%d | StrokeWidth 0', ghostLen, barW, colorRGB, ghostAlpha)
                bandRect  = string.format('Rectangle 0,0,%.2f,%d,1,1 | Fill Color %s,%d | StrokeWidth 0', bandLen, barW, colorRGB, barAlpha)
            elseif orient == 'right' then
                x = 0
                y = i * step
                local ghostX = maxH - ghostLen
                local bandX  = maxH - bandLen
                ghostRect = string.format('Rectangle %.2f,0,%.2f,%d,1,1 | Fill Color %s,%d | StrokeWidth 0', ghostX, ghostLen, barW, colorRGB, ghostAlpha)
                bandRect  = string.format('Rectangle %.2f,0,%.2f,%d,1,1 | Fill Color %s,%d | StrokeWidth 0', bandX, bandLen, barW, colorRGB, barAlpha)
            else
                x = i * step
                y = 0
                local ghostY = maxH - ghostLen
                local bandY  = maxH - bandLen
                ghostRect = string.format('Rectangle 0,%.2f,%d,%.2f,1,1 | Fill Color %s,%d | StrokeWidth 0', ghostY, barW, ghostLen, colorRGB, ghostAlpha)
                bandRect  = string.format('Rectangle 0,%.2f,%d,%.2f,1,1 | Fill Color %s,%d | StrokeWidth 0', bandY, barW, bandLen, colorRGB, barAlpha)
            end

            SKIN:Bang('!SetOption', meterName, 'X', tostring(x))
            SKIN:Bang('!SetOption', meterName, 'Y', tostring(y))
            SKIN:Bang('!SetOption', meterName, 'Shape', ghostRect)
            SKIN:Bang('!SetOption', meterName, 'Shape2', bandRect)
        end
    end

    return 0
end