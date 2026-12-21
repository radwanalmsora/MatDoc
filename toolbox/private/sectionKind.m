function kind = sectionKind(title)
%SECTIONKIND Classify a help section: "code", "text" or "plain".

t = lower(strtrim(string(title)));
if any(t == ["example", "examples", "example usage", "usage", "syntax"])
    kind = "code";
elseif any(t == ["input", "inputs", "output", "outputs", "argument", ...
        "arguments", "parameter", "parameters", "name-value arguments", ...
        "name-value argument", "name-value pair arguments", "returns", ...
        "options", "properties"]) || startsWith(t, "fields")
    kind = "text";
else
    kind = "plain";
end
end
