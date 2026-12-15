classdef tExampleScripts < matlab.unittest.TestCase
    %TEXAMPLESCRIPTS Check that the example scripts are warning-free.

    properties ( TestParameter )
        % List of scripts that should run without warnings or errors.
        Script = {"S01_DataProcessing", "S02_TrendDecomposition", ...
            "S03_NonParametricVolatility", "S04_ModelBasedVolatility"}
    end % properties ( TestParameter )

    methods ( TestClassSetup )

        function filterTestOnCI( testCase )

            ci = getenv( "GITHUB_ACTIONS" ) == "true";
            testCase.assumeFalse( ci, ...
                "This test only runs locally, not in CI systems." )

        end % filterTestOnCI

    end % methods ( TestClassSetup )

    methods ( TestMethodSetup )

        function setupScriptWorkspace( testCase )

            fixture = matlab.unittest.fixtures.WorkingFolderFixture();
            testCase.applyFixture( fixture );
            figures = findall( groot, "Type", "figure" );
            testCase.addTeardown( @() deleteTestFigures( figures ) );
            randomState = rng();
            testCase.addTeardown( @() rng( randomState ) );

        end % setupScriptWorkspace

    end % methods ( TestMethodSetup )

    methods ( Test )

        function tScriptIsWarningFree( testCase, Script )

            f = @() runScript( Script );
            testCase.verifyWarningFree( f, ...
                "The " + Script + " script was not warning-free." )

        end % tScriptIsWarningFree

    end % methods ( Test )

end % classdef

function runScript( script )

arguments ( Input )
    script (1, 1) string {mustBeMember( script, ...
        ["S01_DataProcessing", "S02_TrendDecomposition", ...
        "S03_NonParametricVolatility", "S04_ModelBasedVolatility"] )}
end % arguments ( Input )

% Every case creates its own data in the fixture's working folder.
S01_DataProcessing
switch script
    case "S02_TrendDecomposition"
        S02_TrendDecomposition
    case "S03_NonParametricVolatility"
        S03_NonParametricVolatility
    case "S04_ModelBasedVolatility"
        S03_NonParametricVolatility
        S04_ModelBasedVolatility
end % switch

end % runScript

function deleteTestFigures( originalFigures )

arguments ( Input )
    originalFigures (:, 1) matlab.ui.Figure
end % arguments ( Input )

figures = findall( groot, "Type", "figure" );
delete( setdiff( figures, originalFigures ) )

end % deleteTestFigures
