classdef tMatDoc < matlab.unittest.TestCase
%TMATDOC Unit tests for MatDoc. Run with: runtests("tests")

    properties (Access = private)
        SampleFolder (1,1) string
        TempFolder (1,1) string
    end

    methods (TestClassSetup)
        function addToolboxToPath(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(root, 'toolbox')));
            testCase.SampleFolder = string(fullfile(root, 'examples', 'sample'));
        end
    end

    methods (TestMethodSetup)
        function createTempFolder(testCase)
            fixture = testCase.applyFixture( ...
                matlab.unittest.fixtures.TemporaryFolderFixture);
            testCase.TempFolder = string(fixture.Folder);
        end
    end

    methods (Test)
        function versionIsOneZeroZero(testCase)
            testCase.verifyEqual(matdocVersion(), "1.0.0");
        end

        function parsesSingleOutputFunction(testCase)
            info = matdocParse(fullfile(testCase.SampleFolder, "addNumbers.m"));
            testCase.verifyEqual(info.Name, "addNumbers");
            testCase.verifyEqual(info.Type, "function");
            testCase.verifyEqual(info.Summary, "Add two numbers together.");
            testCase.verifyEqual(info.Inputs, ["a", "b"]);
            testCase.verifyEqual(info.Outputs, "total");
            testCase.verifyEqual(info.Signature, "total = addNumbers(a, b)");
            testCase.verifyTrue(info.HasHelp);
            testCase.verifyEqual([info.Sections.Title], ["Inputs", "Outputs", "Example"]);
            testCase.verifyEqual(info.SeeAlso, ["scaleVector", "plus"]);
            testCase.verifySubstring(info.Description, "returns the sum of A and B");
        end

        function parsesMultiOutputFunction(testCase)
            info = matdocParse(fullfile(testCase.SampleFolder, "scaleVector.m"));
            testCase.verifyEqual(info.Outputs, ["scaled", "originalNorm"]);
            testCase.verifyEqual(info.Inputs, ["v", "factor"]);
            testCase.verifyEqual(info.Signature, ...
                "[scaled, originalNorm] = scaleVector(v, factor)");
        end

        function parsesScript(testCase)
            info = matdocParse(fullfile(testCase.SampleFolder, "demoScript.m"));
            testCase.verifyEqual(info.Type, "script");
            testCase.verifyEqual(info.Summary, "Demonstrate the sample functions.");
        end

        function reportsMissingHelp(testCase)
            info = matdocParse(fullfile(testCase.SampleFolder, "noHelp.m"));
            testCase.verifyFalse(info.HasHelp);
            testCase.verifyEqual(info.Signature, "y = noHelp(x)");
        end

        function generatesMarkdown(testCase)
            out = matdoc(testCase.SampleFolder, 'OutputFolder', testCase.TempFolder);
            testCase.verifyTrue(isfile(out));
            txt = fileread(out);
            testCase.verifySubstring(txt, "# sample API Reference");
            testCase.verifySubstring(txt, "Add two numbers together.");
            testCase.verifySubstring(txt, "[`scaleVector`](#scaleVector)");
            testCase.verifySubstring(txt, "_No documentation available._");
        end

        function generatesHtml(testCase)
            out = matdoc(testCase.SampleFolder, 'OutputFolder', testCase.TempFolder, ...
                'Format', 'html', 'Title', 'My <API>');
            txt = fileread(out);
            testCase.verifyTrue(endsWith(out, "index.html"));
            testCase.verifySubstring(txt, "<!DOCTYPE html>");
            testCase.verifySubstring(txt, "My &lt;API&gt;");
        end

        function rejectsUnknownFormat(testCase)
            testCase.verifyError( ...
                @() matdoc(testCase.SampleFolder, 'Format', 'pdf'), ...
                'matdoc:invalidFormat');
        end

        function recursiveOptionFindsNestedFiles(testCase)
            src = fullfile(testCase.TempFolder, "src");
            mkdir(fullfile(src, "sub"));
            fid = fopen(fullfile(src, "sub", "hello.m"), 'w');
            fprintf(fid, 'function hello()\n%%HELLO Say hello.\nend\n');
            fclose(fid);
            outDir = fullfile(testCase.TempFolder, "out");

            testCase.verifyError( ...
                @() matdoc(src, 'OutputFolder', outDir), 'matdoc:noSourceFiles');
            out = matdoc(src, 'OutputFolder', outDir, 'Recursive', true);
            testCase.verifySubstring(fileread(out), "Say hello.");
        end
    end
end
