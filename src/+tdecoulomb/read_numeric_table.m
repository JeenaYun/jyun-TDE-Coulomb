function data = read_numeric_table(filename, numberOfColumns)
%READ_NUMERIC_TABLE Read a comment-friendly whitespace/comma numeric table.

fid = fopen(filename, "rt");
if fid < 0
    error("tdecoulomb:OpenFailed", "Cannot open %s.", filename);
end
cleanup = onCleanup(@() fclose(fid)); %#ok<NASGU>

rows = cell(0, 1);
lineNumber = 0;
while true
    line = fgetl(fid);
    if ~ischar(line)
        break
    end
    lineNumber = lineNumber + 1;
    line = strtrim(line);
    if isempty(line) || startsWith(line, "#") || startsWith(line, "%")
        continue
    end
    line = regexprep(line, "[,\t]", " ");
    values = sscanf(line, "%f").';
    if numel(values) ~= numberOfColumns
        error("tdecoulomb:BadColumnCount", ...
            "%s line %d has %d numeric columns; expected %d.", ...
            filename, lineNumber, numel(values), numberOfColumns);
    end
    rows{end + 1, 1} = values; %#ok<AGROW>
end

if isempty(rows)
    error("tdecoulomb:EmptyInput", "No numeric rows found in %s.", filename);
end
data = vertcat(rows{:});
if any(~isfinite(data), "all")
    error("tdecoulomb:NonfiniteInput", "%s contains NaN or Inf.", filename);
end
end
