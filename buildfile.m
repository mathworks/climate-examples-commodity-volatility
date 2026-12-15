function plan = buildfile()
%buildfile Build file for the Commodity Volatility Modelling toolbox.

% Copyright 2022-2026 The MathWorks, Inc.

% Define the build plan.
plan = buildplan( localfunctions() );
plan.DefaultTasks = "package";

% Folders of interest.
prj = plan.RootFolder;
code = fullfile( prj, "tbx", tbxname() );
tests = fullfile( prj, "tests" );

plan("clean") = matlab.buildtool.tasks.CleanTask();

% Add the check task group.
plan("check:code") = matlab.buildtool.tasks.CodeIssuesTask( prj, ...
    "IncludeSubfolders", true, ...
    "Configuration", "factory", ...
    "Description", "Assert that there are no code issues.", ...
    "ErrorThreshold", 0, ...
    "WarningThreshold", 0, ...
    "InfoThreshold", 0 );
plan("check:project") = matlab.buildtool.Task( ...
    "Description", "Run MATLAB project checks", ...
    "Actions", @checkProject, ...
    "Inputs", prj );
plan("check:version") = matlab.buildtool.Task( ...
    "Description", "Check Contents.m and matlab.toml versions match", ...
    "Actions", @checkVersion );

plan("test") = matlab.buildtool.tasks.TestTask( tests, ...
    "Strict", true, ...
    "Description", "Assert that all project tests pass.", ...
    "SourceFiles", code, ...
    "RunOnlyImpactedTests", true, ...
    "TestResults", ".buildtool/test-results.xml", ...
    "CodeCoverageResults", ".buildtool/coverage.xml", ...
    "Dependencies", "check" );

scripts = ["S01_DataProcessing", "S02_TrendDecomposition", ...
    "S03_NonParametricVolatility", "S04_ModelBasedVolatility"];
plan("doc") = matlab.buildtool.Task( ...
    "Dependencies", "test", ...
    "Description", "Export the example scripts as PDFs.", ...
    "Inputs", fullfile( code, scripts + ".m" ), ...
    "Outputs", fullfile( code, scripts + ".pdf" ), ...
    "Actions", @exportPDF );

plan("package") = matlab.buildtool.tasks.PackageTask( ...
    "Commodity_Volatility_Modelling", ...
    "Dependencies", ["doc", "check"] );
plan("package").Actions(end+1) = @versionPackage;

% Recheck the release tag on every package build.
plan("package").DisableIncremental = true;
plan("package").DisableOutputCache = true;

end % buildfile

function name = tbxname()
%TBXNAME Toolbox short name.

name = "comvol";

end % tbxname

function [versionName, versionString] = toolboxVersion()
%TOOLBOXVERSION Read the toolbox name and version from Contents.m.

v = ver( tbxname() );
versionName = v(1).Name;
versionString = v(1).Version;

end % toolboxVersion

function checkProject( ~ )
%CHECKPROJECT Identify and report project issues.

prj = currentProject();
prj.updateDependencies();
checkResults = table( prj.runChecks() );
passed = checkResults.Passed;
if any( ~passed )
    disp( checkResults(~passed, :) )
else
    fprintf( 1, "** All project checks passed.\n\n" )
end % if
assert( all( passed ), "buildfile:checkProject:ProjectCheckFailed", ...
    "At least one project check has failed. " + ...
    "Resolve the failure(s) shown above to continue." )

end % checkProject

function checkVersion( context )
%CHECKVERSION Ensure Contents.m and matlab.toml versions match.

arguments ( Input )
    context (1, 1) matlab.buildtool.TaskContext
end % arguments ( Input )

[versionName, versionString] = toolboxVersion();
tomlFile = fullfile( context.Plan.RootFolder, "matlab.toml" );
toml = readlines( tomlFile );
versionLine = toml(startsWith( toml, "version = " ));
tomlVersion = strip( extractAfter( versionLine, "version = " ), ...
    "both", """" );
assert( isscalar( tomlVersion ) && versionString == tomlVersion, ...
    "buildfile:checkVersion:VersionPackageMismatch", ...
    "%s version %s (from Contents.m) does not " + ...
    "match the package version in matlab.toml.", ...
    versionName, versionString )

end % checkVersion

function exportPDF( context )
%EXPORTPDF Generate PDF versions of the example scripts.

arguments ( Input )
    context (1, 1) matlab.buildtool.TaskContext
end % arguments ( Input )

docIn = context.Task.Inputs.Path;
docOut = context.Task.Outputs.Path;
for fileIdx = 1 : numel( docIn )
    export( docIn(fileIdx), docOut(fileIdx), ...
        "Format", "pdf", ...
        "Run", true );
end % for

end % exportPDF

function versionPackage( ~ )
%VERSIONPACKAGE Ensure the package version matches the release tag.

if strcmp( getenv( "GITHUB_ACTIONS" ), "true" )
    [versionName, versionString] = toolboxVersion();
    ref = string( getenv( "GITHUB_REF" ) );
    gitTagNumber = extractAfter( ref, "refs/tags/v" );
    assert( versionString == gitTagNumber, ...
        "buildfile:versionPackage:VersionTagMismatch", ...
        "%s package version %s (from Contents.m) does not " + ...
        "match the current Git tag number (%s).", ...
        versionName, versionString, gitTagNumber )
end % if

end % versionPackage
