function receiver = read_receiver_model(filename)
%READ_RECEIVER_MODEL Read the 13-column rectangular format in rec.txt.

data = tdecoulomb.read_numeric_table(filename, 13);
receiver.segmentId = data(:, 1);
receiver.patchId = data(:, 2);
receiver.patchesInLayer = data(:, 3);
receiver.reference = data(:, 4:6);
receiver.length = data(:, 7);
receiver.width = data(:, 8);
receiver.strikeDegrees = data(:, 9);
receiver.dipDegrees = data(:, 10);
receiver.topography = data(:, 11);
receiver.strikeSlip = data(:, 12);
receiver.dipSlip = data(:, 13);
receiver.raw = data;

if any(receiver.length <= 0) || any(receiver.width <= 0)
    error("tdecoulomb:BadReceiverSize", ...
        "Receiver length and width must be positive.");
end
if any(receiver.dipDegrees < 0 | receiver.dipDegrees > 90)
    error("tdecoulomb:BadDip", "Receiver dip must be in [0, 90] degrees.");
end
end
