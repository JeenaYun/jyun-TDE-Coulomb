function factor = unit_factor(unitName, quantity)
%UNIT_FACTOR Factor converting a supported unit to SI.

unitName = lower(strtrim(string(unitName)));
quantity = lower(string(quantity));

if quantity == "length"
    switch unitName
        case "m"
            factor = 1;
        case "km"
            factor = 1e3;
        case "cm"
            factor = 1e-2;
        case "mm"
            factor = 1e-3;
        otherwise
            error("tdecoulomb:BadLengthUnit", ...
                "Unsupported length unit '%s'. Use m, km, cm, or mm.", unitName);
    end
elseif quantity == "stress"
    switch unitName
        case "pa"
            factor = 1;
        case "kpa"
            factor = 1e3;
        case "mpa"
            factor = 1e6;
        case "bar"
            factor = 1e5;
        otherwise
            error("tdecoulomb:BadStressUnit", ...
                "Unsupported stress unit '%s'. Use Pa, kPa, MPa, or bar.", unitName);
    end
else
    error("tdecoulomb:BadQuantity", "Unknown unit quantity '%s'.", quantity);
end
end
