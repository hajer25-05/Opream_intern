const assetPathPrefix = "https://www.figma.com/api/mcp/asset/c13b236d-2c5d-408a-bfab-482a8873bffd";
const imgFileDockLight = `${assetPathPrefix}/4891d.svg`;
const imgFrame82 = `${assetPathPrefix}/749a3.png`;
const imgDeskLight = `${assetPathPrefix}/9209e.svg`;
const imgLine8 = `${assetPathPrefix}/b4bec.svg`;

function Frame60({ className }: { className?: string }) {
  return (
    <div className={className || "bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] overflow-clip relative rounded-[20px] w-[60px]"} data-node-id="36:468">
      <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="36:467">
        Full time
      </p>
    </div>
  );
}

function FileDockLight({ className }: { className?: string }) {
  return (
    <div className={className || "relative size-[24px]"} data-node-id="37:684" data-name="File_dock_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgFileDockLight} />
    </div>
  );
}

function DeskLight({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[38px] size-[24px] top-[422px]"} data-node-id="47:710" data-name="Desk_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgDeskLight} />
    </div>
  );
}

export default function IPhone13141() {
  return (
    <div className="bg-white relative size-full" data-node-id="42:658" data-name="iPhone 13 & 14 - 1">
      <CodeConnectSnippet data-node-id="42:659" data-name="Status bar - iPhone">
        {/* iOS and iPadOS 26 component */}
        <StatusBarIPhone textTime="9:41" time="9:41" />
      </CodeConnectSnippet>
      <div className="absolute h-[210px] left-[16px] overflow-clip rounded-[20px] top-[75px] w-[358px]" data-node-id="42:670">
        <div aria-hidden className="absolute inset-0 pointer-events-none rounded-[20px]">
          <img alt="" className="absolute max-w-none object-cover rounded-[20px] size-full" src={imgFrame82} />
          <div className="absolute bg-[rgba(29,77,161,0.5)] inset-0 rounded-[20px]" />
        </div>
      </div>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Bold'] font-bold leading-[normal] left-[180.5px] not-italic text-[24px] text-black text-center top-[298px] whitespace-nowrap" data-node-id="46:690">
        Fronted Development Intern
      </p>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[108px] not-italic text-[#1d4da1] text-[14px] text-center top-[339px] whitespace-nowrap" data-node-id="46:692">
        Tech Solutions
      </p>
      <div className="absolute bg-[rgba(29,77,161,0.35)] left-[20px] overflow-clip rounded-[20px] size-[30px] top-[334px]" data-node-id="46:694">
        <FileDockLight className="absolute left-[3px] size-[24px] top-[3px]" />
      </div>
      <div className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[40px] overflow-clip rounded-[20px] top-[382px] w-[60px]" data-node-id="47:704">
        <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="I47:704;36:467">
          Hybird
        </p>
      </div>
      <Frame60 className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[calc(25%+27.5px)] overflow-clip rounded-[20px] top-[382px] w-[60px]" />
      <DeskLight />
      <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[62px] not-italic text-[#5b5454] text-[12px] top-[427px] whitespace-nowrap" data-node-id="47:718">
        3 months
      </p>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[64.5px] not-italic text-[14px] text-black text-center top-[476px] whitespace-nowrap" data-node-id="47:725">
        About the role
      </p>
      <ul className="-translate-x-1/2 [word-break:break-word] absolute block font-['Inter:Regular'] font-normal leading-[0] left-[187.5px] list-disc not-italic text-[#5b5454] text-[14px] text-center top-[502px] w-[359px]" data-node-id="47:727">
        <li className="mb-0 ms-[21px]">
          <span className="leading-[normal]">Departments: Computer Science, Information Technology, Information Systems, Computer Engineering, and related departments.</span>
        </li>
        <li className="mb-0 ms-[21px]">
          <span className="leading-[normal]">Academic levels: University students and recent graduates; exact eligible levels to be confirmed.</span>
        </li>
        <li className="mb-0 ms-[21px]">
          <span className="leading-[normal]">Minimum GPA: Not specified.</span>
        </li>
        <li className="mb-0 ms-[21px]">
          <span className="leading-[normal]">Required skills: Basic computer skills, logical thinking, and willingness to learn web development.</span>
        </li>
        <li className="ms-[21px]">
          <span className="leading-[normal]">Programming knowledge: Basic HTML, CSS, and JavaScript is recommended.</span>
        </li>
      </ul>
      <div className="absolute flex h-px items-center justify-center left-[17px] top-[719px] w-[358px]" data-node-id="47:740">
        <div className="flex-none rotate-[-179.84deg]">
          <div className="h-0 relative w-[358.001px]">
            <div className="absolute inset-[-1px_0_0_0]">
              <img alt="" className="block max-w-none size-full" src={imgLine8} />
            </div>
          </div>
        </div>
      </div>
      <div className="absolute flex h-px items-center justify-center left-[20px] top-[461px] w-[358px]" data-node-id="73:5990">
        <div className="flex-none rotate-[-179.84deg]">
          <div className="h-0 relative w-[358.001px]">
            <div className="absolute inset-[-1px_0_0_0]">
              <img alt="" className="block max-w-none size-full" src={imgLine8} />
            </div>
          </div>
        </div>
      </div>
      <div className="absolute bg-[#1d4da1] h-[53px] left-[16px] overflow-clip rounded-[20px] top-[749px] w-[358px]" data-node-id="47:742">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[179px] not-italic text-[16px] text-center text-white top-[17px] whitespace-nowrap" data-node-id="47:743">
          Apply Now
        </p>
      </div>
    </div>
  );
}
