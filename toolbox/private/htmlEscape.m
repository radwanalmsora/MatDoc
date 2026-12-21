function s = htmlEscape(s)
%HTMLESCAPE Escape the characters that are special in HTML.
s = string(s);
s = replace(s, "&", "&amp;");
s = replace(s, "<", "&lt;");
s = replace(s, ">", "&gt;");
s = replace(s, '"', "&quot;");
end
