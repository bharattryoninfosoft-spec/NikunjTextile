using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace NikunjTextile.Class
{
    public class GodownLocationMaster
    {
        public int GodownLocationID { get; set; }
        public int SrNo { get; set; }
        public string LocationTitle { get; set; }
        public int GodownID { get; set; }
        public bool IsUsed { get; set; }
    }
}